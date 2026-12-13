# Sourced by install.sh after the configuration preflight.

download() {
    curl --fail --silent --show-error --location --retry 3 --output "$2" "$1"
}

verify_sha256() {
    local actual
    [[ "$2" =~ ^[[:xdigit:]]{64}$ ]] || die "Checksum SHA-256 tidak ditemukan untuk ${1##*/}"
    if command -v sha256sum >/dev/null 2>&1; then
        actual=$(sha256sum < "$1")
    else
        actual=$(shasum -a 256 < "$1")
    fi
    [[ "${actual%% *}" == "$2" ]] || die "Checksum SHA-256 tidak cocok untuk ${1##*/}"
}

install_dependencies() {
    local tool
    local missing=false
    local -a admin=()
    for tool in git curl tar gzip zsh cc make unzip rg fzf node npm; do
        if ! command -v "$tool" >/dev/null 2>&1; then
            missing=true
            break
        fi
    done
    if ! "$missing" && { command -v fd >/dev/null 2>&1 || command -v fdfind >/dev/null 2>&1; }; then
        return
    fi

    if [[ "$platform" == Darwin ]]; then
        if ! command -v brew >/dev/null 2>&1; then
            download https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh "$work_dir/homebrew-install.sh"
            /bin/bash "$work_dir/homebrew-install.sh"
            hash -r
        fi
        brew install zsh ripgrep fd fzf node
    else
        if (( EUID != 0 )); then
            command -v sudo >/dev/null 2>&1 || die "sudo diperlukan untuk memasang paket sistem."
            admin=(sudo)
        fi
        if command -v apt-get >/dev/null 2>&1; then
            "${admin[@]}" apt-get update
            "${admin[@]}" apt-get install -y ca-certificates git curl tar gzip zsh build-essential unzip ripgrep fd-find fzf nodejs npm
        elif command -v dnf >/dev/null 2>&1; then
            "${admin[@]}" dnf install -y ca-certificates git curl tar gzip zsh gcc make unzip ripgrep fd-find fzf nodejs npm
        else
            die "Pemasangan paket Linux memerlukan APT atau DNF."
        fi
    fi
}

place_binary() {
    local source=$1 name=$2 staged
    [[ ! -e "$bin_dir/$name" && ! -L "$bin_dir/$name" ]] ||
        die "$bin_dir/$name sudah ada. Pindahkan file tersebut untuk memberi tempat pada versi yang kompatibel."
    staged=$(mktemp "$bin_dir/.dotfiles-${name}.XXXXXXXX")
    if ! install -m 0755 "$source" "$staged" || ! mv -f -- "$staged" "$bin_dir/$name"; then
        rm -f -- "$staged"
        die "Gagal memasang $name."
    fi
}

nvim_compatible() {
    nvim --clean --headless -l "$work_dir/check-nvim.lua" >/dev/null 2>&1
}

tree_sitter_compatible() {
    local version
    version=$(tree-sitter --version 2>/dev/null) || return 1
    [[ "$version" =~ ^tree-sitter\ ([0-9]+)\.([0-9]+)\.([0-9]+) ]] || return 1
    (( BASH_REMATCH[1] > 0 || BASH_REMATCH[2] > 26 ||
       (BASH_REMATCH[2] == 26 && BASH_REMATCH[3] >= 1) ))
}

install_tools() {
    local os nvim_platform archive url sum nvim_sum tree_sum k9s_sum
    local arch=$1 release_arch=$2 tree_arch=$3
    local kubectl_version=${KUBECTL_VERSION:-v1.37.2}
    local kubectx_version=v0.9.5 tool
    local nvim_version=v0.12.6 tree_version=v0.27.2 k9s_version=v0.51.0 helm_version=v3.22.2

    case "$platform/$arch" in
        Linux/x86_64)
            nvim_sum=474430d53e6264f6d6dd18db42d6dc9df3a1b56ca9e88a325bbf860e1a811d87
            tree_sum=7ed56d152c52437397b9fcaa43cf341f49933cecc1ca291843f0d347c6e2cb3a
            k9s_sum=c3752ad51a5a4015a113819c4eeb6e55a4d0e4b8e652494797532f6fc8161dd7
            ;;
        Linux/arm64)
            nvim_sum=8f1f64a0bdb97247034038c3823c6cbad5bdf9ecd5751b85494b71c3ee04c815
            tree_sum=34fcc5c4fa7bdd2058a2a45a03b6eb9a49b03a93b6d52ec750f99b1516d98d33
            k9s_sum=3ee05c82e5f9198928a4e86133608ba6a2c10a2244d6a7789e820f78319d640c
            ;;
        Darwin/x86_64)
            nvim_sum=481424f1dbc85f637d57e47d27d042aa9c883e5a4fe9ee64fc4ee9573b221998
            tree_sum=fefe3a26e93d4ef7a16711c18587801d7d96c3dec3305db112fe4143cd900d91
            k9s_sum=7e8802c57c45a0cd389e8fc38472243fe4cf48d8ad5957e189ce370e19e5eda0
            ;;
        Darwin/arm64)
            nvim_sum=1dbd148222b051ba6c307c4d17a318ed083df018a4f6a5a0ce46955ffc9ab87b
            tree_sum=5a08b66e5713b0c69691611250b2191d07139647a3c6e39ba85954284b634d2d
            k9s_sum=9b8c0e8f461e5d33aeee43a67f5ef4aff646a008a786887b8266cbb153c610cc
            ;;
    esac

    case "$platform" in
        Linux) os=linux; nvim_platform=linux ;;
        Darwin) os=darwin; nvim_platform=macos ;;
    esac

    install_dependencies
    mkdir -p -- "$bin_dir"
    printf '%s\n' 'assert(vim.fn.has("nvim-0.12") == 1, "Neovim 0.12+ diperlukan")' > "$work_dir/check-nvim.lua"

    if ! nvim_compatible; then
        local nvim_release=nvim-$nvim_platform-$arch
        local nvim_dir=$HOME/.local/opt/nvim-${nvim_version#v}
        [[ ! -e "$bin_dir/nvim" && ! -L "$bin_dir/nvim" ]] ||
            die "$bin_dir/nvim tidak kompatibel. Pindahkan file tersebut sebelum menjalankan ulang setup."
        if [[ ! -x "$nvim_dir/bin/nvim" ]]; then
            archive=$nvim_release.tar.gz
            download "https://github.com/neovim/neovim/releases/download/$nvim_version/$archive" "$work_dir/$archive"
            verify_sha256 "$work_dir/$archive" "$nvim_sum"
            tar -xzf "$work_dir/$archive" -C "$work_dir"
            mkdir -p -- "${nvim_dir%/*}"
            mv -- "$work_dir/$nvim_release" "$nvim_dir"
        fi
        ln -s -- "$nvim_dir/bin/nvim" "$bin_dir/nvim"
        hash -r
        nvim_compatible || die "Neovim hasil instalasi gagal dijalankan."
    fi

    if ! tree_sitter_compatible; then
        archive=tree-sitter-$nvim_platform-$tree_arch.gz
        download "https://github.com/tree-sitter/tree-sitter/releases/download/$tree_version/$archive" "$work_dir/$archive"
        verify_sha256 "$work_dir/$archive" "$tree_sum"
        gzip -dc "$work_dir/$archive" > "$work_dir/tree-sitter"
        place_binary "$work_dir/tree-sitter" tree-sitter
    fi

    if ! command -v kubectl >/dev/null 2>&1; then
        url=https://dl.k8s.io/release/$kubectl_version/bin/$os/$release_arch/kubectl
        download "$url" "$work_dir/kubectl"
        download "$url.sha256" "$work_dir/kubectl.sha256"
        verify_sha256 "$work_dir/kubectl" "$(cat "$work_dir/kubectl.sha256")"
        place_binary "$work_dir/kubectl" kubectl
    fi

    if ! command -v helm >/dev/null 2>&1; then
        archive=helm-$helm_version-$os-$release_arch.tar.gz
        url=https://get.helm.sh/$archive
        download "$url" "$work_dir/$archive"
        download "$url.sha256sum" "$work_dir/helm.sha256sum"
        read -r sum _ < "$work_dir/helm.sha256sum" || [[ -n "$sum" ]]
        verify_sha256 "$work_dir/$archive" "$sum"
        tar -xzf "$work_dir/$archive" -C "$work_dir" "$os-$release_arch/helm"
        place_binary "$work_dir/$os-$release_arch/helm" helm
    fi

    if ! command -v k9s >/dev/null 2>&1; then
        archive=k9s_${platform}_$release_arch.tar.gz
        download "https://github.com/derailed/k9s/releases/download/$k9s_version/$archive" "$work_dir/$archive"
        verify_sha256 "$work_dir/$archive" "$k9s_sum"
        mkdir -p -- "$work_dir/k9s"
        tar -xzf "$work_dir/$archive" -C "$work_dir/k9s"
        place_binary "$work_dir/k9s/k9s" k9s
    fi

    if ! command -v kubectx >/dev/null 2>&1 || ! command -v kubens >/dev/null 2>&1; then
        git clone --quiet --depth 1 --branch "$kubectx_version" --config advice.detachedHead=false \
            https://github.com/ahmetb/kubectx.git "$work_dir/kubectx"
        for tool in kubectx kubens; do
            if ! command -v "$tool" >/dev/null 2>&1; then
                place_binary "$work_dir/kubectx/$tool" "$tool"
            fi
        done
    fi
}

install_oh_my_zsh() {
    [[ ! -r "$zsh_framework/oh-my-zsh.sh" ]] || return 0
    [[ ! -e "$zsh_framework" && ! -L "$zsh_framework" ]] ||
        die "$zsh_framework sudah ada tetapi oh-my-zsh.sh tidak ditemukan."
    printf 'Pasang  Oh My Zsh\n'
    mkdir -p -- "${zsh_framework%/*}"
    git clone --quiet --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "$work_dir/oh-my-zsh"
    mv -- "$work_dir/oh-my-zsh" "$zsh_framework"
}
