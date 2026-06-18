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

# Stow each package — stow mirrors the directory structure into $HOME
stow --target="$HOME" --restow bash
echo "  Stowed: bash (.config/bash/)"

stow --target="$HOME" --restow git
echo "  Stowed: git (.gitconfig)"

# Create prompt_active.sh symlink pointing to bear by default
# (stow handles the .config/bash/ dir, we just need this one extra link)
if [ ! -f "$HOME/.config/bash/prompt_active.sh" ]; then
    ln -sf "$HOME/.config/bash/bear_prompt.sh" "$HOME/.config/bash/prompt_active.sh"
    echo "  Active prompt: bear (run 'wildmode' to switch)"
fi

# Patch ~/.bashrc on lxplus or ~/.zshrc on mac to source the loop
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
echo "Done! Run: source ~/.bashrc  (or ~/.zshrc on mac)"
