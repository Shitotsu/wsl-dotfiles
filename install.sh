#!/usr/bin/env bash
set -euo pipefail

usage() {
    printf 'Usage: %s [--dry-run] [--backup]\n' "${0##*/}"
}

dry_run=false
allow_backups=false
while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry-run) dry_run=true ;;
        --backup) allow_backups=true ;;
        -h|--help) usage; exit 0 ;;
        *) usage >&2; exit 2 ;;
    esac
    shift
done

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
config_dir=${XDG_CONFIG_HOME:-$HOME/.config}
k9s_dir=${K9S_CONFIG_DIR:-$config_dir/k9s}
zsh_dir=${ZDOTDIR:-$HOME}
theme_dir=${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes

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
parents=(
    "$HOME"
    "$HOME"
    "$zsh_dir"
    "$config_dir"
    "$config_dir"
    "$k9s_dir"
    "$k9s_dir"
    "$theme_dir"
)

conflicts=0
for index in "${!sources[@]}"; do
    source_path=$repo_dir/home/${sources[index]}
    target_path=${parents[index]}/${source_path##*/}
    if [[ ! -e "$source_path" ]]; then
        printf 'Missing source %s\n' "$source_path" >&2
        exit 1
    fi
    if [[ -L "$target_path" && $(readlink "$target_path") == "$source_path" ]]; then
        printf 'Linked   %s\n' "$target_path"
    elif [[ -e "$target_path" || -L "$target_path" ]]; then
        if "$allow_backups"; then
            printf 'Replace  %s (with backup)\n' "$target_path"
        else
            printf 'Conflict %s\n' "$target_path" >&2
            conflicts=$((conflicts + 1))
        fi
    else
        printf 'Link     %s\n' "$target_path"
    fi
done

if "$dry_run"; then
    exit 0
fi
if (( conflicts > 0 )); then
    printf 'Run with --backup to preserve existing files before linking.\n' >&2
    exit 1
fi

backup_dir=
for index in "${!sources[@]}"; do
    source_path=$repo_dir/home/${sources[index]}
    parent_dir=${parents[index]}
    target_path=$parent_dir/${source_path##*/}
    if [[ -L "$target_path" && $(readlink "$target_path") == "$source_path" ]]; then
        continue
    fi
    mkdir -p -- "$parent_dir"

    backup_path=
    if [[ -e "$target_path" || -L "$target_path" ]]; then
        if ! "$allow_backups"; then
            printf 'Destination appeared during install: %s\n' "$target_path" >&2
            exit 1
        fi
        if [[ -z "$backup_dir" ]]; then
            backup_dir=$(mktemp -d "$HOME/.dotfiles-backup.XXXXXXXX")
            printf 'Backups  %s\n' "$backup_dir"
        fi
        backup_path=$backup_dir/${sources[index]}
        mkdir -p -- "${backup_path%/*}"
        mv -- "$target_path" "$backup_path"
    fi

    if ! ln -s -- "$source_path" "$parent_dir/"; then
        if [[ -n "$backup_path" && ! -e "$target_path" && ! -L "$target_path" ]]; then
            mv -- "$backup_path" "$target_path"
        fi
        exit 1
    fi
done
