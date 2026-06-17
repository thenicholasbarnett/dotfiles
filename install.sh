#!/usr/bin/env bash
# install.sh — run once to symlink dotfiles into place
# Works on lxplus (AFS) and macOS

set -e

DOTFILES="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
mkdir -p ~/.config/bash

echo "Installing dotfiles from $DOTFILES..."

# Prompt files live in repo but are NOT auto-sourced directly —
# only the active one is symlinked as prompt_active.sh
ln -sf "$DOTFILES/bash/bear_prompt.sh"    ~/.config/bash/bear_prompt.sh
ln -sf "$DOTFILES/bash/wild_prompt.sh"    ~/.config/bash/wild_prompt.sh

# Default active prompt: bear
ln -sf "$DOTFILES/bash/bear_prompt.sh"    ~/.config/bash/prompt_active.sh
echo "  Active prompt: bear (run 'wildmode' to switch)"

# Always symlink these
ln -sf "$DOTFILES/bash/prompt_utils.sh"   ~/.config/bash/prompt_utils.sh
ln -sf "$DOTFILES/bash/aliases_common.sh" ~/.config/bash/aliases_common.sh

# Detect machine and symlink the right aliases
if hostname | grep -q "lxplus"; then
    ln -sf "$DOTFILES/bash/aliases_lxplus.sh" ~/.config/bash/aliases_local.sh
    echo "  Detected lxplus — linking lxplus aliases"
elif [[ "$OSTYPE" == "darwin"* ]]; then
    ln -sf "$DOTFILES/bash/aliases_mac.sh" ~/.config/bash/aliases_local.sh
    echo "  Detected macOS — linking mac aliases"
else
    echo "  Unknown machine type — skipping local aliases"
fi

# Symlink gitconfig
ln -sf "$DOTFILES/git/gitconfig" ~/.gitconfig
echo "  Linked gitconfig"

# Add sourcing loop to ~/.bashrc if not already there
# The loop sources everything EXCEPT bear_prompt.sh and wild_prompt.sh directly
if ! grep -q "config/bash" ~/.bashrc; then
    cat >> ~/.bashrc << 'EOF'

# Source modular bash configs
for f in ~/.config/bash/*.sh; do
    [[ "$f" == *bear_prompt.sh ]] && continue
    [[ "$f" == *wild_prompt.sh ]] && continue
    [ -f "$f" ] && source "$f"
done
EOF
    echo "  Patched ~/.bashrc"
else
    echo "  ~/.bashrc already patched, skipping"
fi

echo ""
echo "Done! Run: source ~/.bashrc"
