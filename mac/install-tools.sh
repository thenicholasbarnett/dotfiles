#!/bin/bash
# install-tools.sh — install CLI tools on macOS via Homebrew
# Run from the dotfiles repo: ./mac/install-tools.sh

set -e

# Check for Homebrew
if ! command -v brew &>/dev/null; then
    echo "Homebrew not found. Install it first:"
    echo '  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
    exit 1
fi

echo "Installing CLI tools for macOS..."

brew install \
    neovim \
    zoxide \
    yazi \
    bat \
    ripgrep \
    fd \
    fzf \
    starship \
    stow \
    tmux \
    htop \
    zsh-autosuggestions \
    zsh-syntax-highlighting \
    thefuck

echo ""
echo "Done! Restart your shell or run: source ~/.zshrc"
