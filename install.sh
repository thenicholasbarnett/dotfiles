#!/usr/bin/env bash
# install.sh — use GNU stow to symlink dotfiles into place
# Works on lxplus (AFS) and macOS

set -e

DOTFILES="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$DOTFILES"

# Check stow is available
if ! command -v stow &>/dev/null; then
    echo "GNU stow not found. Install it first:"
    echo "  macOS:  brew install stow"
    echo "  lxplus: stow is available at /usr/bin/stow"
    exit 1
fi

echo "Installing dotfiles from $DOTFILES..."

# Remove any old symlinks that predate stow (so stow can adopt cleanly)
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
    "$HOME/.gitconfig"
do
    [ -L "$f" ] && rm "$f" && echo "    removed $f"
done

mkdir -p "$HOME/.config/bash"

# Stow each package
stow --target="$HOME" --restow bash
echo "  Stowed: bash → ~/.config/bash/"

stow --target="$HOME" --restow git
echo "  Stowed: git  → ~/.gitconfig"

# Create prompt_active.sh pointing to bear by default
if [ ! -f "$HOME/.config/bash/prompt_active.sh" ]; then
    ln -sf "$HOME/.config/bash/bear_prompt.sh" "$HOME/.config/bash/prompt_active.sh"
    echo "  Active prompt: bear (run 'wildmode' to switch)"
fi

# Patch shell rc file with sourcing loop
_patch_shell_rc() {
    local rcfile=$1
    if ! grep -q "config/bash" "$rcfile" 2>/dev/null; then
        cat >> "$rcfile" << 'EOF'

# Source modular bash configs
for f in ~/.config/bash/*.sh; do
    [[ "$f" == *bear_prompt.sh ]] && continue
    [[ "$f" == *wild_prompt.sh ]] && continue
    [ -f "$f" ] && source "$f"
done
EOF
        echo "  Patched $rcfile"
    else
        echo "  $rcfile already patched, skipping"
    fi
}

if hostname | grep -q "lxplus"; then
    _patch_shell_rc "$HOME/.bashrc"
elif [[ "$OSTYPE" == "darwin"* ]]; then
    _patch_shell_rc "$HOME/.zshrc"
fi

echo ""
echo "Done! Run: source ~/.zshrc  (or ~/.bashrc on lxplus)"
