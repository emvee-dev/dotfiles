#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd -- "$(dirname -- "$(realpath -- "${BASH_SOURCE[0]}")")" && pwd)"
ZSH_PATH="$(command -v zsh)"
current_shell="$(getent passwd "${USER:-$(id -un)}" | cut -d: -f7)"

if [[ "$current_shell" != "$ZSH_PATH" ]]; then
    chsh -s "$ZSH_PATH"
fi

mkdir -p "$HOME/.local/bin"

# Remove links to dotfiles that were deleted from this repository.
while IFS= read -r -d '' link; do
    link_target="$(readlink -- "$link")"
    if [[ "$link_target" == "$DOTFILES_DIR/"* && ! -e "$link_target" ]]; then
        printf 'Removing stale symlink: %s -> %s\n' "$link" "$link_target"
        rm -f -- "$link"
    fi
done < <(find "$HOME" "$HOME/.local/bin" -maxdepth 1 -type l -print0)
# Install exactly the locked dependency tree, without running package scripts.
YAMLLS_DIR="$HOME/.local/share/yaml-language-server"
mkdir -p "$YAMLLS_DIR"
install -m 0644 "$DOTFILES_DIR"/config/yaml-language-server/package{,-lock}.json "$YAMLLS_DIR/"
npm ci --prefix "$YAMLLS_DIR" --ignore-scripts --no-audit --no-fund
ln -sfn "$YAMLLS_DIR/node_modules/.bin/yaml-language-server" \
    "$HOME/.local/bin/yaml-language-server"

while IFS= read -r -d '' source; do
    filename="${source##*/}"
    target="$HOME/.$filename"

    printf 'Creating symlink: %s -> %s\n' "$target" "$source"
    ln -sfn "$source" "$target"
done < <(find "$DOTFILES_DIR/shell" -maxdepth 1 -type f -print0)

if ! grep -Fqx "$DOTFILES_DIR/gitconfig" \
    <<< "$(git config --global --get-all include.path 2>/dev/null || true)"; then
    git config --global --add include.path "$DOTFILES_DIR/gitconfig"
fi

while IFS= read -r -d '' source; do
    filename="${source##*/}"
    target="$HOME/.local/bin/$filename"

    printf 'Creating symlink: %s -> %s\n' "$target" "$source"
    ln -sfn "$source" "$target"
done < <(find "$DOTFILES_DIR/bin" -maxdepth 1 -type f -print0)

# Make "task start" and "task stop" also start and stop Timewarrior.
TIMEW_HOOK=/usr/share/timewarrior/ext/on-modify.timewarrior
if [[ -f "$TIMEW_HOOK" ]]; then
    mkdir -p "$HOME/.task/hooks"
    ln -sfn "$TIMEW_HOOK" "$HOME/.task/hooks/on-modify.timewarrior"
fi

NVIM_DIR="$DOTFILES_DIR/nvim-conf"
if [[ ! -d "$NVIM_DIR/lua" || ! -f "$NVIM_DIR/init.lua" ]]; then
    printf 'Neovim config submodule is missing: %s (run git submodule update --init --recursive).\n' \
        "$NVIM_DIR" >&2
    exit 1
fi

while IFS= read -r -d '' source; do
    relative="${source#"$NVIM_DIR"/}"
    target="$HOME/.config/nvim/$relative"

    mkdir -p "$(dirname "$target")"
    printf 'Creating symlink: %s -> %s\n' "$target" "$source"
    ln -sfn "$source" "$target"
done < <(find "$NVIM_DIR" -type f \( -path "$NVIM_DIR/init.lua" -o -path "$NVIM_DIR/lua/*" \) -print0)

# Machines that use the Docker engine on Windows have no minikube.
if command -v minikube >/dev/null 2>&1; then
    minikube config set driver "$(<"$DOTFILES_DIR/config/minikube/driver")"
fi
