#!/usr/bin/env bash
# install.sh — symlink dotfiles into place (stow or manual fallback)
# Works on lxplus (AFS) and macOS

set -e

DOTFILES="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$DOTFILES"

echo "Installing dotfiles from $DOTFILES..."

# Remove old symlinks that predate stow or the new structure
echo "  Clearing old symlinks..."
for f in \
    "$HOME/.config/bash/aliases_common.sh" \
    "$HOME/.config/bash/aliases_lxplus.sh" \
    "$HOME/.config/bash/aliases_local.sh" \
    "$HOME/.config/bash/aliases_mac.sh" \
    "$HOME/.config/bash/bear_prompt.sh" \
    "$HOME/.config/bash/wild_prompt.sh" \
    "$HOME/.config/bash/prompt_utils.sh" \
    "$HOME/.config/bash/prompt_active.sh" \
    "$HOME/.config/bash/aliases/aliases_common.sh" \
    "$HOME/.config/bash/aliases/aliases_lxplus.sh" \
    "$HOME/.config/bash/aliases/aliases_local.sh" \
    "$HOME/.config/bash/aliases/aliases_mac.sh" \
    "$HOME/.config/bash/prompts/bear_prompt.sh" \
    "$HOME/.config/bash/prompts/wild_prompt.sh" \
    "$HOME/.config/bash/prompts/prompt_utils.sh" \
    "$HOME/.config/bash/prompts/prompt_active.sh" \
    "$HOME/.config/shell/aliases/aliases_common.sh" \
    "$HOME/.config/shell/aliases/aliases_lxplus.sh" \
    "$HOME/.config/shell/aliases/aliases_mac.sh" \
    "$HOME/.config/shell/prompts/bear_prompt.sh" \
    "$HOME/.config/shell/prompts/wild_prompt.sh" \
    "$HOME/.config/shell/prompts/prof_prompt.sh" \
    "$HOME/.config/shell/prompts/prompt_utils.sh" \
    "$HOME/.config/shell/prompts/prompt_active.sh" \
    "$HOME/.gitconfig"
do
    [ -L "$f" ] && rm "$f" && echo "    removed $f"
done

# Back up existing rc files that would conflict with stow
for f in "$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.vimrc" "$HOME/.tmux.conf" "$HOME/.gitconfig"; do
    if [ -f "$f" ] && [ ! -L "$f" ]; then
        mv "$f" "${f}.bak"
        echo "    backed up $f → ${f}.bak"
    fi
done

mkdir -p "$HOME/.config/shell/prompts" "$HOME/.config/shell/aliases"

if command -v stow &>/dev/null; then
    stow --target="$HOME" --restow bash
    echo "  Stowed: bash  → ~/.bashrc"
    stow --target="$HOME" --restow shell
    echo "  Stowed: shell → ~/.config/shell/{prompts,aliases}/"
    stow --target="$HOME" --restow zsh
    echo "  Stowed: zsh  → ~/.zshrc"
    stow --target="$HOME" --restow git
    echo "  Stowed: git  → ~/.gitconfig"
    stow --target="$HOME" --restow vim
    echo "  Stowed: vim  → ~/.vimrc"
    stow --target="$HOME" --restow tmux
    echo "  Stowed: tmux → ~/.tmux.conf"
    stow --target="$HOME" --restow hypr
    echo "  Stowed: hypr → ~/.config/hypr/"
    stow --target="$HOME" --restow kitty
    echo "  Stowed: kitty → ~/.config/kitty/"
    stow --target="$HOME" --restow waybar
    echo "  Stowed: waybar → ~/.config/waybar/"
    stow --target="$HOME" --restow swaylock
    echo "  Stowed: swaylock → ~/.config/swaylock/"
else
    echo "  stow not found — falling back to manual symlinks"
    ln -sf "$DOTFILES/bash/.bashrc" "$HOME/.bashrc"
    for f in "$DOTFILES"/shell/.config/shell/aliases/*.sh; do
        ln -sf "$f" "$HOME/.config/shell/aliases/$(basename "$f")"
    done
    for f in "$DOTFILES"/shell/.config/shell/prompts/*.sh; do
        ln -sf "$f" "$HOME/.config/shell/prompts/$(basename "$f")"
    done
    ln -sf "$DOTFILES/zsh/.zshrc" "$HOME/.zshrc"
    ln -sf "$DOTFILES/git/.gitconfig" "$HOME/.gitconfig"
    ln -sf "$DOTFILES/vim/.vimrc" "$HOME/.vimrc"
    ln -sf "$DOTFILES/tmux/.tmux.conf" "$HOME/.tmux.conf"
    echo "  Linked: bash  → ~/.bashrc"
    echo "  Linked: shell → ~/.config/shell/{prompts,aliases}/"
    echo "  Linked: zsh  → ~/.zshrc"
    echo "  Linked: git  → ~/.gitconfig"
    echo "  Linked: vim  → ~/.vimrc"
    echo "  Linked: tmux → ~/.tmux.conf"
fi

echo ""
printf "Done! Run: \e[1;97;44msource ~/.bashrc\e[0m or \e[1;97;44msource ~/.zshrc\e[0m\n"
