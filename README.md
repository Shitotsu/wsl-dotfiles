# Dotfiles

Configuration for Zsh, Neovim with LazyVim, and Kubernetes tools. Full installation supports Ubuntu and Debian (including WSL), Fedora, and macOS on x86_64 and ARM64.

| Component | What's included |
| --- | --- |
| Zsh | Oh My Zsh, Git plugin, `ai-jp` theme, Kubernetes aliases, and shell completion for kubectl and Helm |
| Neovim | LazyVim, plugins from the lockfile, `dark-2026` theme, Tree-sitter, LSP configuration, and a floating terminal |
| Kubernetes | kubectl, Helm 3, K9s, kubectx, kubens, the active context in the shell prompt, and K9s aliases |
| Bash | Shell configuration and Kubernetes context in the prompt |
| Windows Terminal | Ubuntu profile with the Dark+ color scheme and 3270 Nerd Font |

## Set up a new machine

You need Git, Bash, and an internet connection to download packages. On Linux, installing system packages may require `sudo`. On macOS, use the Xcode Command Line Tools. The script installs Homebrew if it needs it to install dependencies.

Clone this repository from your Git remote. Replace `REPO_URL` with the URL of your dotfiles repository.

```sh
git clone https://github.com/Shitotsu/wsl-dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh --backup
```

The script installs the required tools, symlinks your configuration to this checkout, and sets up LazyVim plugins in headless mode. Run `exec zsh` if your terminal is currently using another shell. Install any additional runtimes needed for the languages you use in LazyVim.

| Option | Behavior |
| --- | --- |
| `--backup` | Move conflicting configuration files to the `~/.dotfiles-backup.*` directory printed by the script |
| `--dry-run` | Preview the changes without creating symlinks, downloading files, or installing packages |
| `--config-only` | Create only the symlinks on a machine that already has the required tools |

Keep the checkout in the same location so the symlinks continue to work. To restore your previous configuration, remove each symlink and restore the corresponding file from the backup directory.

## Machine-specific settings

- Save the kubeconfig from your cluster provider to `~/.kube/config` or point `KUBECONFIG` to another file. The script uses the kubectl already on your `PATH`. On a fresh installation, set `KUBECTL_VERSION` if your cluster requires a different version, for example `KUBECTL_VERSION=v1.36.8 ./install.sh --backup`. Use a kubectl version within one minor version of the server. [Kubernetes version skew policy](https://kubernetes.io/releases/version-skew-policy/#kubectl)
- The script respects `XDG_CONFIG_HOME`, `K9S_CONFIG_DIR`, `ZDOTDIR`, `ZSH`, `ZSH_CUSTOM`, and `NVIM_APPNAME` when these environment variables are set. Use the same values when running the tools. [K9s configuration locations](https://github.com/derailed/k9s#k9s-configuration)
- Save machine-specific Zsh settings in `~/.zshrc.local` and Bash aliases in `~/.bash_aliases`. The `kv` alias requires the `kubectl-vsphere` plugin provided by your vSphere environment.
- In Windows Terminal, open **Settings → Open JSON file** and back up your existing settings. Use the example settings as a reference for key bindings and profile appearance. For another WSL distribution, apply the font, color scheme, and bell settings to that distribution's profile. Install 3270 Nerd Font in Windows to display terminal icons. [settings.json](windows-terminal/settings.json)

## Sync across machines

Commit your configuration changes and push them to your Git remote. On another machine, run `git pull --ff-only` from the checkout. Rerun `./install.sh --backup` if configuration files were added or the LazyVim lockfile changed.
