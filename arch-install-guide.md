# Arch Install Guide

Step-by-step guide to recreate the Arch Linux + Hyprland setup from bare metal. Adjust partition sizes, drive names, and usernames if adapting for a different machine.

## Hardware

| Component | Model |
|---|---|
| CPU | i5-13600K (Intel integrated GPU, no discrete) |
| Monitor | LG HDR WQHD 3840x2160 via HDMI-A-2 |
| NVMe SSD | Samsung 980 Pro 2TB (dual boot Windows 11 + Arch) |
| HDD | WD Blue 1TB (Ubuntu, untouched) |
| Motherboard | MSI (Click BIOS 5) |
| Keyboard | NuPhy Air75 (Bluetooth, win/mac switch must be on Win) |
| Mouse | Logitech Pebble (Bluetooth) |

## What You Need

- Ventoy USB with an Arch ISO (see [ventoy](https://github.com/thenicholasbarnett/ventoy))
- Internet connection (Ethernet is easiest; Wi-Fi works via `iwctl`)
- This guide open on another device (phone, laptop, etc.)

### Repos on the USB

Keep clones of the rebuild repos on the Ventoy USB's data partition so everything needed is physically on the drive — no network required to start:

| Repo | Purpose |
|---|---|
| [dotfiles](https://github.com/thenicholasbarnett/dotfiles) | Portable shell, vim, git configs (this repo) |
| [arch-love](https://github.com/thenicholasbarnett/arch-love) | Machine-specific Hyprland desktop configs |
| [ventoy](https://github.com/thenicholasbarnett/ventoy) | USB ISO management scripts |

To put repos on the USB (from any machine with git):

```bash
mkdir -p /path/to/Ventoy/repos
cd /path/to/Ventoy/repos
git clone https://github.com/thenicholasbarnett/dotfiles.git
git clone https://github.com/thenicholasbarnett/arch-love.git
git clone https://github.com/thenicholasbarnett/ventoy.git
```

Then during a rebuild, after mounting the USB, copy them off:

```bash
cp -r /run/media/nicky/Ventoy/repos/dotfiles ~/.dotfiles
cp -r /run/media/nicky/Ventoy/repos/arch-love ~/arch-love
```

Or skip this and just clone from GitHub after connecting to the network (step 7).

## 1. Boot the Arch ISO

Boot from the Ventoy USB (F11 for boot picker in BIOS). Secure Boot must be disabled. Select the Arch ISO — you'll land in a root shell.

Verify UEFI mode:

```bash
ls /sys/firmware/efi/efivars
```

### Connect to the internet

Ethernet should work automatically. For Wi-Fi:

```bash
iwctl
station wlan0 scan
station wlan0 get-networks
station wlan0 connect "Your Network"
exit
```

Verify:

```bash
ping -c 3 archlinux.org
```

### Sync the clock

```bash
timedatectl set-ntp true
```

## 2. Partition the Drive

List drives to find yours:

```bash
lsblk
```

For reference, the current layout on NVMe (`/dev/nvme0n1`):

| Partition | Size | Purpose |
|---|---|---|
| p1 | 100 MB | EFI System Partition (shared) |
| p2 | 16 MB | Microsoft Reserved |
| p3 | ~953 GB | Windows 11 (C:) |
| p4 | 775 MB | Windows Recovery |
| p5 | 4 GB | Linux swap |
| p6 | ~905 GB | Arch root (ext4, mounted at /) |

### Dual-boot (existing Windows)

Only create the swap and root partitions. **Do not touch the Windows or EFI partitions.**

```bash
fdisk /dev/nvme0n1
# n → new partition → +4G (swap)
# n → new partition → remaining space (root)
# t → set swap partition type to "Linux swap" (type 19)
# w → write and exit
```

### Clean single-boot install

```bash
fdisk /dev/nvme0n1
# g                          (new GPT table — erases everything)
# n → +512M                  (EFI)
# t → 1 (EFI System)
# n → +4G                    (swap)
# t → 19 (Linux swap)
# n → remaining              (root)
# w
```

### Format

Adjust partition numbers to match your layout:

```bash
# EFI (skip if dual-booting — it already exists)
mkfs.fat -F32 /dev/nvme0n1p1

# Swap
mkswap /dev/nvme0n1p5
swapon /dev/nvme0n1p5

# Root
mkfs.ext4 /dev/nvme0n1p6
```

### Mount

```bash
mount /dev/nvme0n1p6 /mnt
mount --mkdir /dev/nvme0n1p1 /mnt/boot/efi
```

## 3. Install the Base System

```bash
pacstrap -K /mnt base linux linux-firmware sudo networkmanager grub efibootmgr os-prober zsh git base-devel stow neovim
```

Generate fstab:

```bash
genfstab -U /mnt >> /mnt/etc/fstab
```

## 4. Configure the System

Chroot in:

```bash
arch-chroot /mnt
```

### Timezone and locale

```bash
ln -sf /usr/share/zoneinfo/America/Chicago /etc/localtime
hwclock --systohc
```

Edit `/etc/locale.gen` — uncomment `en_US.UTF-8 UTF-8`, then:

```bash
locale-gen
echo "LANG=en_US.UTF-8" > /etc/locale.conf
```

### Hostname

```bash
echo "love" > /etc/hostname
```

### Users

```bash
passwd                            # set root password
useradd -m -G wheel -s /bin/zsh nicky
passwd nicky                      # set user password
EDITOR=nvim visudo                # uncomment: %wheel ALL=(ALL:ALL) ALL
```

### Bootloader (GRUB)

```bash
grub-install --target=x86_64-efi --efi-directory=/boot/efi --bootloader-id=GRUB
```

Edit `/etc/default/grub`:

```
GRUB_TIMEOUT=10
GRUB_TIMEOUT_STYLE=menu
GRUB_DEFAULT=saved
GRUB_SAVEDEFAULT=true
GRUB_DISABLE_OS_PROBER=false
```

Then:

```bash
grub-mkconfig -o /boot/grub/grub.cfg
```

Verify Windows is detected in the output (if dual-booting).

### Enable services

```bash
systemctl enable NetworkManager
systemctl enable bluetooth
```

### Reboot

```bash
exit              # leave chroot
umount -R /mnt
reboot
```

Remove the USB. Boot into Arch, log in as `nicky`.

## 5. Connect to the Internet (Post-Reboot)

Ethernet should connect automatically. For Wi-Fi:

```bash
nmcli device wifi list
nmcli device wifi connect "Your Network" password "yourpassword"
```

## 6. SSH Keys and GitHub

```bash
ssh-keygen -t ed25519 -C "thenicholasbarnett@gmail.com"
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
cat ~/.ssh/id_ed25519.pub
```

Copy the public key, add it at https://github.com/settings/keys, then test:

```bash
ssh -T git@github.com
```

## 7. Clone the Repos

```bash
git clone git@github.com:thenicholasbarnett/dotfiles.git ~/.dotfiles
git clone git@github.com:thenicholasbarnett/arch-love.git ~/arch-love
```

Or copy from the Ventoy USB if you preloaded the repos (see "Repos on the USB" above).

## 8. Install Dotfiles

```bash
cd ~/.dotfiles && ./install.sh
source ~/.zshrc
```

## 9. Install arch-love (Packages + Configs)

```bash
cd ~/arch-love && ./install.sh
```

This installs all pacman packages and symlinks all configs and scripts.

## 10. Install yay (AUR Helper)

```bash
git clone https://aur.archlinux.org/yay.git ~/yay
cd ~/yay && makepkg -si
```

Then install AUR packages:

```bash
yay -S --needed mpvpaper bibata-cursor-theme sddm
```

## 11. Enable Display Manager

```bash
sudo systemctl enable sddm
sudo systemctl start sddm
```

This starts the login screen. Log in and Hyprland should be available as a session.

## 12. Hyprland Plugins

```bash
hyprpm update
hyprpm add dynamic-cursors
hyprpm enable dynamic-cursors
```

## 13. Kitty Themes

The `kitty-random` script picks from themes in `~/.config/kitty/themes/`. Download them:

```bash
mkdir -p ~/.config/kitty/themes
kitty +kitten themes
```

Select and save these themes (one at a time — the picker installs them):
- Tokyo Night
- Catppuccin Frappe
- Rose Pine
- Gruvbox Dark Soft

For special use (not in random rotation):
- Kanagawa
- Catppuccin Latte (light — used by `ref` popup script)

## 14. Cursor Theme

The Bibata cursor was installed via yay in step 10. The Hyprland config (`hyprland.lua`) already sets `XCURSOR_THEME=Bibata-Modern-Ice`. Restart Hyprland for it to take effect.

## 15. Bluetooth Devices

```bash
bluetoothctl
power on
scan on
# Wait for your devices to appear, then:
pair <MAC_ADDRESS>
trust <MAC_ADDRESS>
connect <MAC_ADDRESS>
exit
```

NuPhy Air75: make sure the win/mac switch is on **Win** for the Super key to work as Mod4.

## 16. Media (Videos and Pictures)

These are too large for git. Re-download or copy from a backup.

### Video wallpapers

```bash
mkdir -p ~/Videos/{fields,forest,waterfall,waves,wallpapers}
```

Download videos with `yt-dlp`, then symlink into rotation:

```bash
ln -s ../waves/video-name.webm ~/Videos/wallpapers/waves-short-name.webm
```

### Lock screen paintings

```bash
mkdir -p ~/Pictures/{monet,van-gogh,picasso,warhol}
mkdir -p ~/Pictures/wallpapers/lock
```

Copy images into artist folders (kebab-case filenames), then symlink into rotation:

```bash
ln -s ../../monet/monet-painting.jpg ~/Pictures/wallpapers/lock/monet-painting.jpg
```

### Screenshots directory

```bash
mkdir -p ~/Pictures/screenshots
```

## 17. Node and Claude Code

Node was installed via pacman. Install Claude Code:

```bash
sudo npm install -g @anthropic-ai/claude-code
```

## 18. Enable SSH Server (optional)

For LAN access from other machines:

```bash
sudo systemctl enable sshd
sudo systemctl start sshd
```

## Verification Checklist

Run the test suites:

```bash
cd ~/.dotfiles && ./test.sh
cd ~/arch-love && ./test.sh
```

Then verify manually:

- [ ] GRUB shows both Arch and Windows (if dual-booting)
- [ ] Hyprland launches from SDDM
- [ ] WiFi / Ethernet connected
- [ ] Audio works (pipewire — test with a video wallpaper)
- [ ] Bluetooth keyboard + mouse paired
- [ ] kitty opens (Super+Enter)
- [ ] wofi launches (Super+Space)
- [ ] Video wallpaper playing
- [ ] Lock screen works (Super+Ctrl+L)
- [ ] Prompts working (`prompt bear`, `prompt starship`)
- [ ] `help` command works (`help k`, `help to`)
- [ ] Screenshots work (Super+S, Super+Shift+S)
- [ ] Clipboard history works (Super+Shift+V)
- [ ] Power menu works (Super+Q)
