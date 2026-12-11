# Dotfiles

Personal configuration for Linux, WSL, and macOS, with a separate Windows Terminal settings file.

| Tool | Configuration |
| --- | --- |
| Zsh | Oh My Zsh Git plugin, `ai-jp` prompt, Kubernetes aliases and completions, optional GPG and nvm integration |
| Bash | Bash startup and login files, plus the Kubernetes context prompt |
| Neovim | LazyVim configuration, plugin lockfile, theme, language servers, and floating terminal |
| Kubernetes | Shared Bash/Zsh context prompt, K9s preferences, and K9s aliases |
| Windows Terminal | Keybindings and the Ubuntu profile with Dark+ and 3270 Nerd Font |

## Install on another device

Install Bash, Git, and Zsh. Clone from your Git remote, or copy `dotfiles.bundle` to the new device and clone it as shown here.

```sh
git clone ./dotfiles.bundle ~/dotfiles
```

For the custom Zsh theme and Git plugin, install Oh My Zsh before linking the dotfiles if its checkout is absent.

```sh
git clone https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
```

```sh
cd ~/dotfiles
./install.sh --dry-run
./install.sh --backup
```

The installer creates symlinks to this checkout. Keep the checkout in place and edit the tracked files here. `--backup` moves existing files and directories into the printed `~/.dotfiles-backup.*` directory before replacing them. To undo a change, remove the installed symlink and move the corresponding backup back. The installer uses `XDG_CONFIG_HOME`, `K9S_CONFIG_DIR`, `ZDOTDIR`, and `ZSH_CUSTOM` when set.

Install Neovim and the tools you use, such as `kubectl`, Helm, K9s, `kubectx`, and `kubens`, through your package manager. Start Neovim to bootstrap LazyVim, then run `:Lazy restore` to match the plugin lockfile. The Kubernetes prompt shows the active context with `kubectl` installed and adds a connection indicator when GNU `timeout` or `gtimeout` is available.

## Windows Terminal

In Windows Terminal, open **Settings → Open JSON file** and save a backup of the current file. Use [settings.json](windows-terminal/settings.json) as the source for the keybindings and Ubuntu profile appearance. On a different WSL distribution, copy the font, color scheme, and bell settings into its generated profile and select that profile as your default. Install 3270 Nerd Font on Windows to match the prompt glyphs.

## Device-specific settings

Keep Kubernetes credentials in your local kubeconfig and sign in to clusters through your usual tooling on each device. Put machine-specific shell settings in `~/.zshrc.local` or Bash's existing `~/.bash_aliases`. Set your Git identity locally with `git config --global user.name "Your Name"` and `git config --global user.email "you@example.com"` if it is missing. Keep SSH and GPG keys, auth files, and histories outside this repository.

## Sync changes

With a Git host, push changes from one device and run `git pull --ff-only` on another. If a device was cloned from a bundle, set its pushable remote with `git remote set-url origin <repo-url>`. For offline transfers, refresh the bundle after committing changes.

```sh
git bundle create ../dotfiles.bundle main HEAD
```
