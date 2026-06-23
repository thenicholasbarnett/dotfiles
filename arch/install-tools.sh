#!/bin/bash
# install-tools.sh — install CLI tools on Arch Linux (love)
# Run from the dotfiles repo: ./arch/install-tools.sh
# Desktop configs (Hyprland, kitty, waybar, etc.) are managed by arch-love

set -e

echo "Installing CLI tools for Arch..."

# Core CLI tools
sudo pacman -S --needed \
    neovim \
    zoxide \
    yazi \
    bat \
    ripgrep \
    fd \
    fzf \
    starship \
    stow \
    tmux

echo ""
echo "Note: Desktop tools (kitty, hyprland, waybar, etc.) are managed by"
echo "~/arch-love/packages.sh — run that separately for the full desktop stack."
echo ""
echo "Done! Restart your shell or run: source ~/.zshrc"
