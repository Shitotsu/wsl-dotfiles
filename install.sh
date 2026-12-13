#!/usr/bin/env bash
set -euo pipefail

usage() {
    cat <<USAGE
Penggunaan: ${0##*/} [--backup] [--dry-run] [--config-only]

  --backup       Cadangkan konfigurasi lama sebelum memasang symlink.
  --dry-run      Tampilkan rencana tanpa mengubah file atau mengunduh paket.
  --config-only  Pasang symlink saja, tanpa menginstal tool atau plugin.
USAGE
}

die() {
    printf '%s\n' "$*" >&2
    exit 1
}

dry_run=false
allow_backups=false
config_only=false
while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry-run) dry_run=true ;;
        --backup) allow_backups=true ;;
        --config-only) config_only=true ;;
        -h|--help) usage; exit 0 ;;
        *) usage >&2; exit 2 ;;
    esac
    shift
done

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
platform=$(uname -s)
config_dir=${XDG_CONFIG_HOME:-$HOME/.config}
k9s_dir=$config_dir/k9s
if [[ "$platform" == Darwin && -z "${XDG_CONFIG_HOME:-}" ]]; then
    k9s_dir=$HOME/Library/Application\ Support/k9s
fi
k9s_dir=${K9S_CONFIG_DIR:-$k9s_dir}
zsh_dir=${ZDOTDIR:-$HOME}
zsh_framework=${ZSH:-$HOME/.oh-my-zsh}
theme_dir=${ZSH_CUSTOM:-$zsh_framework/custom}/themes
nvim_app=${NVIM_APPNAME:-nvim}

sources=(
    .profile
    .bashrc
    .zshrc
    .config/kube-prompt.sh
    .config/nvim
    .config/k9s/config.yaml
    .config/k9s/aliases.yaml
    .oh-my-zsh/custom/themes/ai-jp.zsh-theme
)
targets=(
    "$HOME/.profile"
    "$HOME/.bashrc"
    "$zsh_dir/.zshrc"
    "$config_dir/kube-prompt.sh"
    "$config_dir/$nvim_app"
    "$k9s_dir/config.yaml"
    "$k9s_dir/aliases.yaml"
    "$theme_dir/ai-jp.zsh-theme"
)

link_matches() {
    [[ -L "$2" && $(readlink "$2") == "$1" ]]
}

conflicts=0
for index in "${!sources[@]}"; do
    source_path=$repo_dir/home/${sources[index]}
    target_path=${targets[index]}
    [[ -e "$source_path" ]] || die "File sumber tidak ditemukan: $source_path"

    if link_matches "$source_path" "$target_path"; then
        printf 'Terpasang %s\n' "$target_path"
    elif [[ -e "$target_path" || -L "$target_path" ]]; then
        if "$allow_backups"; then
            printf 'Cadangkan %s\n' "$target_path"
        else
            printf 'Konflik   %s\n' "$target_path" >&2
            conflicts=$((conflicts + 1))
        fi
    else
        printf 'Tautkan   %s\n' "$target_path"
    fi
done

if ! "$config_only"; then
    case "$platform" in
        Linux|Darwin) ;;
        *) die "Sistem operasi belum didukung: $platform. Untuk symlink saja gunakan --config-only." ;;
    esac
    case "$(uname -m)" in
        x86_64|amd64) arch=x86_64; release_arch=amd64; tree_arch=x64 ;;
        aarch64|arm64) arch=arm64; release_arch=arm64; tree_arch=arm64 ;;
        *) die "Setup penuh mendukung x86_64 dan ARM64." ;;
    esac

    kubectl_version=${KUBECTL_VERSION:-v1.37.2}
    [[ "$kubectl_version" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] ||
        die "KUBECTL_VERSION harus berupa versi seperti v1.37.2."

    printf 'Siapkan   Zsh, Oh My Zsh, Neovim, Tree-sitter, kubectl, Helm, K9s, kubectx, kubens, dan plugin LazyVim\n'
fi

if "$dry_run"; then
    exit 0
fi
if (( conflicts > 0 )); then
    die "Gunakan --backup untuk mencadangkan konfigurasi yang sudah ada."
fi

lock_dir=$HOME/.dotfiles-install.lock
mkdir -- "$lock_dir" 2>/dev/null ||
    die "Gagal membuat $lock_dir. Periksa apakah proses setup lain masih berjalan."
trap 'rm -rf -- "$lock_dir"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
work_dir=$lock_dir/work
mkdir -- "$work_dir"

if ! "$config_only"; then
    bin_dir=$HOME/.local/bin
    if [[ "$platform" == Darwin ]]; then
        PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
    fi
    export PATH="$bin_dir:$PATH"
    source "$repo_dir/scripts/install-tools.sh"
    install_tools "$arch" "$release_arch" "$tree_arch"
    install_oh_my_zsh
fi

backup_dir=
for index in "${!sources[@]}"; do
    source_path=$repo_dir/home/${sources[index]}
    target_path=${targets[index]}
    if link_matches "$source_path" "$target_path"; then
        continue
    fi
    mkdir -p -- "${target_path%/*}"

    backup_path=
    if [[ -e "$target_path" || -L "$target_path" ]]; then
        "$allow_backups" || die "Tujuan sudah ada: $target_path"
        if [[ -z "$backup_dir" ]]; then
            backup_dir=$(mktemp -d "$HOME/.dotfiles-backup.XXXXXXXX")
            printf 'Backup    %s\n' "$backup_dir"
        fi
        backup_path=$backup_dir/${sources[index]}
        mkdir -p -- "${backup_path%/*}"
        mv -- "$target_path" "$backup_path"
    fi

    if ! ln -s -- "$source_path" "$target_path"; then
        if [[ -n "$backup_path" && ! -e "$target_path" && ! -L "$target_path" ]]; then
            mv -- "$backup_path" "$target_path"
        fi
        die "Gagal menautkan $target_path."
    fi
done

if ! "$config_only"; then
    printf 'Pasang   Plugin LazyVim\n'
    cp -- "$repo_dir/home/.config/nvim/lazy-lock.json" "$work_dir/lazy-lock.json"
    DOTFILES_LAZY_LOCKFILE=$work_dir/lazy-lock.json \
        nvim --headless -S "$repo_dir/scripts/bootstrap-lazyvim.lua" +qa ||
        die "Bootstrap LazyVim gagal. Periksa output Neovim lalu jalankan ulang setup."
    printf 'Selesai. Buka Zsh dengan exec zsh.\n'
fi
