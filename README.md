# Dotfiles

Konfigurasi untuk Zsh, Neovim dengan LazyVim, dan tool Kubernetes. Instalasi penuh mendukung Ubuntu/Debian (termasuk WSL), Fedora, dan macOS pada x86_64 dan ARM64.

| Komponen | Yang disiapkan |
| --- | --- |
| Zsh | Oh My Zsh, plugin Git, tema `ai-jp`, alias Kubernetes, dan completion untuk kubectl dan Helm |
| Neovim | LazyVim, plugin dari lockfile, tema `dark-2026`, Tree-sitter, konfigurasi LSP, dan floating terminal |
| Kubernetes | kubectl, Helm 3, K9s, kubectx, kubens, prompt konteks aktif, dan alias K9s |
| Bash | Konfigurasi shell dan prompt konteks Kubernetes |
| Windows Terminal | Profil Ubuntu dengan Dark+ dan 3270 Nerd Font |

## Setup perangkat baru

Siapkan Git, Bash, dan koneksi internet untuk mengunduh paket. Di Linux, pemasangan paket sistem dapat meminta akses `sudo`. Di macOS, gunakan Xcode Command Line Tools. Skrip menyiapkan Homebrew jika diperlukan untuk memasang dependensi.

Klon repositori ini dari remote Git. Ganti `URL_REPO` dengan URL repositori dotfiles Anda.

```sh
git clone URL_REPO ~/dotfiles
cd ~/dotfiles
./install.sh --backup
```

Skrip memasang tool yang diperlukan, menautkan konfigurasi ke checkout ini, dan menyiapkan plugin LazyVim secara headless. Jalankan `exec zsh` jika terminal saat ini masih memakai shell lain. Runtime tambahan untuk bahasa yang diaktifkan di LazyVim dapat dipasang sesuai bahasa yang Anda gunakan.

| Opsi | Perilaku |
| --- | --- |
| `--backup` | Pindahkan konfigurasi yang bentrok ke direktori `~/.dotfiles-backup.*` yang dicetak skrip |
| `--dry-run` | Tampilkan rencana tanpa membuat symlink, mengunduh, atau memasang paket |
| `--config-only` | Pasang symlink saja pada perangkat yang sudah memiliki tool |

Simpan checkout di lokasi yang sama agar symlink tetap berfungsi. Untuk mengembalikan konfigurasi lama, hapus masing-masing symlink lalu kembalikan file yang sesuai dari direktori backup.

## Pengaturan perangkat

- Simpan kubeconfig dari penyedia cluster di `~/.kube/config` atau tunjuk file lain dengan `KUBECONFIG`. Skrip menggunakan kubectl yang sudah ada di `PATH`. Pada instalasi baru, atur `KUBECTL_VERSION` jika cluster membutuhkan versi lain, misalnya `KUBECTL_VERSION=v1.36.8 ./install.sh --backup`. Gunakan kubectl dalam selisih satu versi minor dari server. [Kebijakan versi Kubernetes](https://kubernetes.io/releases/version-skew-policy/#kubectl)
- Skrip mengikuti `XDG_CONFIG_HOME`, `K9S_CONFIG_DIR`, `ZDOTDIR`, `ZSH`, `ZSH_CUSTOM`, dan `NVIM_APPNAME` jika variabel tersebut ada di environment. Gunakan nilai yang sama saat menjalankan tool. [Lokasi konfigurasi K9s](https://github.com/derailed/k9s#k9s-configuration)
- Simpan pengaturan Zsh khusus perangkat di `~/.zshrc.local` dan alias Bash di `~/.bash_aliases`. Alias `kv` memerlukan plugin `kubectl-vsphere` yang disediakan oleh lingkungan vSphere Anda.
- Buka Windows Terminal **Settings → Open JSON file** dan cadangkan pengaturan yang ada. Gunakan [settings.json](windows-terminal/settings.json) sebagai acuan untuk keybinding dan tampilan profil. Untuk distro WSL lain, terapkan font, skema warna, dan pengaturan bell ke profil distro itu. Pasang 3270 Nerd Font di Windows untuk menampilkan ikon terminal.

## Sinkronisasi

Commit perubahan konfigurasi, lalu push ke remote Git Anda. Pada perangkat lain, jalankan `git pull --ff-only` dari checkout. Jalankan kembali `./install.sh --backup` jika ada konfigurasi baru atau lockfile LazyVim berubah.
