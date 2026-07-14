#!/bin/bash
# install-tools.sh — install all packages on Arch Linux (love)
# Run from the dotfiles repo: ./arch/install-tools.sh
# Uses pacman --needed so it's safe to re-run (skips already-installed packages)

set -e

echo "Installing packages for Arch Linux (love)..."
echo ""

# ── Base system ────────────────────────────────────────────────────────────
echo "Base system..."
sudo pacman -S --needed \
    base linux linux-firmware sudo \
    networkmanager \
    grub efibootmgr os-prober \
    man-db man-pages \
    zsh zsh-autosuggestions zsh-syntax-highlighting thefuck git base-devel stow

# ── Hyprland + Wayland ────────────────────────────────────────────────────
echo "Hyprland + Wayland..."
sudo pacman -S --needed \
    hyprland wayland xorg-xwayland \
    waybar wofi kitty \
    mako \
    hyprlock \
    polkit-gnome \
    xdg-desktop-portal-hyprland xdg-desktop-portal \
    wev

# ── Media + wallpapers ────────────────────────────────────────────────────
echo "Media + wallpapers..."
sudo pacman -S --needed \
    hyprpaper mpv \
    imv imagemagick \
    yt-dlp ffmpeg \
    grim slurp

# ── Audio + Bluetooth ─────────────────────────────────────────────────────
echo "Audio + Bluetooth..."
sudo pacman -S --needed \
    pipewire pipewire-pulse wireplumber \
    bluez bluez-utils blueman

# ── GPU (Intel integrated) ────────────────────────────────────────────────
echo "GPU drivers..."
sudo pacman -S --needed \
    intel-media-driver mesa

# ── Fonts ──────────────────────────────────────────────────────────────────
echo "Fonts..."
sudo pacman -S --needed \
    ttf-dejavu ttf-liberation noto-fonts \
    ttf-jetbrains-mono-nerd ttf-firacode-nerd

# ── Editors ────────────────────────────────────────────────────────────────
echo "Editors..."
sudo pacman -S --needed \
    gvim neovim mousepad

# ── CLI tools ──────────────────────────────────────────────────────────────
echo "CLI tools..."
sudo pacman -S --needed \
    bat ripgrep fd fzf zoxide starship \
    tmux yazi htop less socat fastfetch \
    unzip wget curl openssh cmake

# ── Apps ───────────────────────────────────────────────────────────────────
echo "Apps..."
sudo pacman -S --needed \
    firefox \
    dolphin kde-cli-tools \
    wl-clipboard libnotify \
    nodejs npm \
    spotify-launcher

# ── AUR packages (requires yay) ───────────────────────────────────────────
if command -v yay &>/dev/null; then
    echo "AUR packages..."
    yay -S --needed \
        mpvpaper \
        bibata-cursor-theme \
        eww
else
    echo ""
    echo "Note: yay not found — skipping AUR packages (mpvpaper, bibata-cursor-theme, eww)"
    echo "Install yay: git clone https://aur.archlinux.org/yay.git ~/yay && cd ~/yay && makepkg -si"
fi

echo ""
echo "Done! Restart your shell or run: source ~/.zshrc"
