#!/bin/bash
# install-tools.sh — install shell + CLI packages on Debian (love, on the HDD)
# Run from the dotfiles repo: ./debian/install-tools.sh
# apt skips already-installed packages and the font step checks first, so it's safe to re-run

set -e

echo "Installing packages for Debian (love)..."
echo ""

sudo apt update

# ── Base ───────────────────────────────────────────────────────────────────
echo "Base..."
sudo apt install -y \
    man-db manpages build-essential git stow bash-completion

# zsh is installed so it's available (and so test.sh can parse the zsh
# files), but bash stays the login shell here — no chsh on purpose
sudo apt install -y zsh

# ── Editors ────────────────────────────────────────────────────────────────
echo "Editors..."
sudo apt install -y vim-gtk3 neovim

# ── CLI tools ──────────────────────────────────────────────────────────────
# bat and fd install as batcat/fdfind on Debian — aliased in debian/.bashrc.local
echo "CLI tools..."
sudo apt install -y \
    bat ripgrep fd-find fzf zoxide eza \
    tmux htop less socat fastfetch \
    unzip wget curl jq openssh-client cmake

# ── i3 desktop ─────────────────────────────────────────────────────────────
# Config is stowed from debian/.config/i3/config; these are what it calls
echo "i3..."
sudo apt install -y \
    i3-wm i3status i3lock xss-lock rofi dunst maim xclip feh picom

# ── Polybar ────────────────────────────────────────────────────────────────
# Config + module scripts stowed from debian/.config/polybar/
echo "Polybar..."
sudo apt install -y polybar blueman pavucontrol

# ibus's "English (US)" tray icon glitches in polybar's tray, and there's only one layout
if command -v gsettings &>/dev/null; then
    gsettings set org.freedesktop.ibus.panel show-icon-on-systray false 2>/dev/null || true
fi

# ── Terminal + fonts ───────────────────────────────────────────────────────
echo "Terminal + fonts..."
sudo apt install -y \
    kitty \
    nodejs npm \
    fonts-dejavu fonts-liberation fonts-noto

# ── Starship (upstream binary) ─────────────────────────────────────────────
# Debian's starship lags behind and warns on newer config keys like [cpp]
if ! [ -x "$HOME/.local/bin/starship" ]; then
    echo "Installing starship..."
    mkdir -p "$HOME/.local/bin"
    tmp="$(mktemp -d)"
    wget -q -O "$tmp/starship.tar.gz" \
        "https://github.com/starship/starship/releases/latest/download/starship-x86_64-unknown-linux-musl.tar.gz"
    tar -xzf "$tmp/starship.tar.gz" -C "$tmp"
    install -m755 "$tmp/starship" "$HOME/.local/bin/starship"
    rm -rf "$tmp"
fi

# ── Nerd fonts (not packaged in Debian) ────────────────────────────────────
FONT_DIR="$HOME/.local/share/fonts"
NF_VERSION="v3.4.0"
for font in JetBrainsMono FiraCode; do
    if ls "$FONT_DIR/$font"/*.ttf &>/dev/null; then
        echo "Nerd font $font already installed"
        continue
    fi
    echo "Installing $font Nerd Font..."
    mkdir -p "$FONT_DIR/$font"
    tmp="$(mktemp -d)"
    wget -q -O "$tmp/$font.zip" \
        "https://github.com/ryanoasis/nerd-fonts/releases/download/$NF_VERSION/$font.zip"
    unzip -q -o "$tmp/$font.zip" '*.ttf' -d "$FONT_DIR/$font"
    rm -rf "$tmp"
done
fc-cache -f "$FONT_DIR"

# ── Wallpaper ──────────────────────────────────────────────────────────────
# i3 runs ~/.fehbg on start; feh writes it the first time a wallpaper is set
DOTFILES="$(cd "$(dirname "$0")/.." && pwd)"
if [ ! -f "$HOME/.fehbg" ]; then
    feh --bg-fill "$DOTFILES/img/warhol/endangered-species/sea-turtle.jpg" 2>/dev/null \
        || echo "Wallpaper: run feh --bg-fill <image> from inside X to set it"
fi

echo ""
echo "Done! Open a new terminal or run: source ~/.bashrc"
