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
    "$HOME/.gitconfig"
do
    [ -L "$f" ] && rm "$f" && echo "    removed $f"
done

mkdir -p "$HOME/.config/bash/prompts" "$HOME/.config/bash/aliases"

if command -v stow &>/dev/null; then
    stow --target="$HOME" --restow bash
    echo "  Stowed: bash → ~/.config/bash/{prompts,aliases}/"
    stow --target="$HOME" --restow git
    echo "  Stowed: git  → ~/.gitconfig"
    stow --target="$HOME" --restow vim
    echo "  Stowed: vim  → ~/.vimrc"
    stow --target="$HOME" --restow tmux
    echo "  Stowed: tmux → ~/.tmux.conf"
else
    echo "  stow not found — falling back to manual symlinks"
    for f in "$DOTFILES"/bash/.config/bash/aliases/*.sh; do
        ln -sf "$f" "$HOME/.config/bash/aliases/$(basename "$f")"
    done
    for f in "$DOTFILES"/bash/.config/bash/prompts/*.sh; do
        ln -sf "$f" "$HOME/.config/bash/prompts/$(basename "$f")"
    done
    ln -sf "$DOTFILES/git/.gitconfig" "$HOME/.gitconfig"
    ln -sf "$DOTFILES/vim/.vimrc" "$HOME/.vimrc"
    ln -sf "$DOTFILES/tmux/.tmux.conf" "$HOME/.tmux.conf"
    echo "  Linked: bash → ~/.config/bash/{prompts,aliases}/"
    echo "  Linked: git  → ~/.gitconfig"
    echo "  Linked: vim  → ~/.vimrc"
    echo "  Linked: tmux → ~/.tmux.conf"
fi

# prompt_active.sh now randomly picks a prompt per session — no symlink needed
echo "  Active prompt: random (picks bear/wild/prof each session)"

# Patch shell rc with updated sourcing loop
_patch_shell_rc() {
    local rcfile=$1
    if ! grep -q "config/bash" "$rcfile" 2>/dev/null; then
        cat >> "$rcfile" << 'EOF'

# Source aliases
for f in ~/.config/bash/aliases/*.sh; do
    [ -f "$f" ] && source "$f"
done

# Source prompt utilities and active prompt
for f in ~/.config/bash/prompts/*.sh; do
    [[ "$f" == *bear_prompt.sh ]] && continue
    [[ "$f" == *wild_prompt.sh ]] && continue
    [[ "$f" == *prof_prompt.sh ]] && continue
    [ -f "$f" ] && source "$f"
done
EOF
        echo "  Patched $rcfile"
    else
        echo "  $rcfile already patched — update the sourcing loop manually if needed"
    fi
}

if hostname | grep -q "lxplus"; then
    _patch_shell_rc "$HOME/.bashrc"
elif [[ "$OSTYPE" == "darwin"* ]]; then
    _patch_shell_rc "$HOME/.zshrc"
fi

echo ""
echo "Done! Run: source ~/.bashrc  (or ~/.zshrc on mac)"
