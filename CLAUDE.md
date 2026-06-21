# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

Shell dotfiles for three platforms: macOS (zsh), CERN lxplus (bash), and Arch Linux (zsh). Organized as GNU stow packages — each top-level folder (`bash/`, `git/`) mirrors `$HOME`. This repo only tracks portable configs that work across all machines — machine-specific desktop configs (Hyprland, kitty, waybar) live directly on the Arch machine, not in this repo.

## Commands

```bash
./install.sh          # symlink everything (uses stow if available, manual fallback)
./test.sh             # validate structure, syntax, aliases, functions, and stow layout
```

No build step. After editing any `.sh` file, test with `./test.sh` and verify syntax with `bash -n <file>` (or `zsh -n` for files with zsh-only syntax like `prof_prompt.sh` and `aliases_common.sh`).

## Architecture

**Stow packages:** `bash/.bashrc` maps to `~/.bashrc`, `shell/.config/shell/` maps to `~/.config/shell/`, `zsh/.zshrc` maps to `~/.zshrc`, `git/.gitconfig` maps to `~/.gitconfig`, `vim/.vimrc` maps to `~/.vimrc`. The `shell` package contains aliases and prompts shared by both shells. Both rc files source everything via two glob loops (one for `aliases/*.sh`, one for `prompts/*.sh`). The prompts loop explicitly skips `bear_prompt.sh`, `wild_prompt.sh`, and `prof_prompt.sh` so only `prompt_active.sh` and `prompt_utils.sh` load at startup. If `stow` is not available (e.g. lxplus), `install.sh` falls back to manual symlinks.

**Prompt system:** `prompt_active.sh` captures the system default PS1 into `_ORIG_PS1` at startup (with fallbacks to `%m%# ` for zsh and `\u@\h \w \$ ` for bash if PS1 is unset). The three fancy prompts (`bear_prompt.sh`, `wild_prompt.sh`, `prof_prompt.sh`) are sourced on-demand via the `prompt` function (e.g. `prompt bear`, `prompt wild`, `prompt prof`, `prompt random`, `prompt lame`) defined in `aliases_common.sh` (in the `shell` package). `prompt lame` restores `_ORIG_PS1` so it returns to whatever the machine's default prompt was. Each prompt file must work in both bash and zsh — they use `ZSH_VERSION` guards for shell-specific hooks (`PROMPT_COMMAND` vs `precmd`/`zle`).

**Platform guards:** `aliases_lxplus.sh` and `aliases_mac.sh` bail out early on the wrong platform, so all files can be symlinked everywhere.

**Sourcing order:** Files are sourced alphabetically by glob. `prompt_active.sh` loads before `prompt_utils.sh`, so `_ORIG_PS1` capture must live in `prompt_active.sh` (not `prompt_utils.sh`).

## Key Constraints

- All prompt and alias files must parse cleanly in both `bash -n` and the target shell. Files with zsh-only syntax (like `precmd()` or `zle`) must guard those blocks behind `[ -n "$ZSH_VERSION" ]`.
- No hardcoded `/Users/` or `/home/` paths — the test suite enforces portability.
- The `prompt lame` case must restore `_ORIG_PS1` and unset all state variables for every prompt mode to allow clean switching.
- Bear and wild prompt face pools use weighted case statements; `_BEAR_POOL_SIZE` / `_WILD_POOL_SIZE` constants must match the number of case entries. The test suite validates this.
- `install.sh` must work without `stow` (manual symlink fallback for lxplus/AFS).

---

# Arch + Hyprland Setup — Context

## The Machine

- **Hostname:** love
- **User:** nicky
- **CPU:** i5-13600K (Intel integrated GPU, no discrete)
- **Monitor:** LG HDR WQHD (3840x2160) via HDMI-A-2
- **NVMe SSD:** Samsung 980 Pro 2TB — dual boot Windows 11 + Arch Linux
- **HDD:** WD Blue 1TB — Ubuntu (untouched)
- **Motherboard:** MSI (Click BIOS 5)
- **Timezone:** America/Chicago
- **Shell:** zsh (interactive), bash (scripts)

## Partition Layout (NVMe: /dev/nvme0n1)

| Partition | Size | Purpose |
|---|---|---|
| p1 | 100 MB | EFI System Partition (shared) |
| p2 | 16 MB | Microsoft Reserved |
| p3 | ~953 GB | Windows 11 (C:) |
| p4 | 775 MB | Windows Recovery |
| p5 | 4 GB | Linux swap |
| p6 | ~905 GB | Arch root (ext4, mounted at /) |

## Boot Setup

- GRUB installed on NVMe EFI partition (/boot/efi)
- GRUB detects Windows via os-prober
- GRUB_TIMEOUT=10, GRUB_TIMEOUT_STYLE=menu, GRUB_DEFAULT=saved
- GRUB_DISABLE_OS_PROBER=false
- NVMe set as first boot device in BIOS
- HDD GRUB (Ubuntu) still accessible via F11 boot picker
- Secure Boot: disabled

## What's Installed

### Base System
- base, linux, linux-firmware, sudo, gvim (clipboard-enabled vim), networkmanager, grub, efibootmgr, os-prober
- NetworkManager enabled and working (Wi-Fi connected via nmcli)
- sddm enabled as login manager

### Hyprland Stack (Wayland — primary session)
- hyprland (v0.55.4), wayland, xorg-xwayland
- hyprlock (v0.9.5 — lock screen, replaced swaylock)
- waybar (status bar)
- wofi (app launcher — bound to Super + R)
- kitty (terminal)
- hyprpaper (wallpaper daemon — installed, not yet configured)
- polkit-gnome (auth agent)
- xdg-desktop-portal-hyprland, xdg-desktop-portal
- wev (Wayland event viewer — for debugging key input)

### Image / Media
- imv (Wayland-native image viewer — use from terminal: `imv ~/Pictures/`)
- gwenview (KDE image viewer — installed but Dolphin file association not working yet, see Known Issues)
- imagemagick (image manipulation — crop borders etc.)

### i3 Stack (X11 — secondary session, not yet configured)
- i3-wm, xorg-server, xorg-xinit
- picom (compositor)
- polybar (status bar)
- dunst (notifications)
- rofi (launcher)

### Shared / System
- pipewire, pipewire-pulse, wireplumber (audio)
- zsh, git, base-devel, stow
- intel-media-driver, mesa (GPU)
- ttf-dejavu, ttf-liberation, noto-fonts
- firefox, htop, unzip, wget, curl, openssh
- dolphin (file manager GUI), kde-cli-tools (required for Dolphin to open files)
- ranger (file manager terminal)
- mousepad (simple text editor)
- wl-clipboard (Wayland clipboard)
- grim, slurp (screenshots)
- bluez, bluez-utils, blueman (Bluetooth — installed and enabled, bluetooth.service running)
- nodejs, npm, claude-code
- yay (AUR helper — built from source)

### NOT installed (needed)
- mako (notifications — listed in autostart but never installed!)
- spotify-launcher

### Bluetooth Devices
- Logitech Pebble mouse (D1:E8:07:97:23:77) — paired and trusted
- NuPhy Air75 keyboard — paired and trusted (win/mac switch must be on Win for Super key to work as Mod4)

### SSH
- ed25519 key generated, added to GitHub
- Dotfiles cloned via SSH: git@github.com:thenicholasbarnett/dotfiles.git

## Hyprland Config

Config file: `~/.config/hypr/hyprland.lua` (Lua format, NOT .conf format — not tracked in dotfiles repo)

Important syntax notes:
- Keybinds: `hl.bind(mainMod .. " + KEY", hl.dsp.exec_cmd("command"))` for external commands
- Built-in dispatchers: `hl.bind(mainMod .. " + C", hl.dsp.window.close())` style
- Autostart block: `hl.on("hyprland.start", function() ... end)` with `hl.exec_cmd("command")` inside
- Do NOT use .conf syntax like `exec-once =` or `bind =` — those will break the config

### Currently in autostart block:
- kitty (terminal on login)
- hyprpaper
- nm-applet
- waybar & hyprpaper & mako
- polkit-gnome
- dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP

### Key bindings:
- Super + Enter — open kitty
- Super + C — close window
- Super + Q — exit Hyprland
- Super + D — dolphin (file manager)
- Super + V — toggle floating window
- Super + R — wofi app launcher
- Super + M — mousepad
- Super + P — pseudo layout
- Super + J — toggle split (dwindle)
- Super + L — lock screen (via ~/.local/bin/lock → hyprlock)
- Super + 1-0 — switch workspace
- Super + Shift + 1-0 — move window to workspace
- Super + arrow keys — move focus
- Super + Ctrl + arrow keys — resize window
- Super + drag — move floating window
- Super + right-drag — resize floating window
- Media keys (volume, brightness, playerctl) work while locked

### Window rules:
- imv windows float automatically
- XWayland drag fix rule
- Suppress maximize events globally

## Lock Screen Setup (hyprlock)

- Config: `~/.config/hypr/hyprlock.conf` (not in dotfiles repo)
- Wrapper script: `~/.local/bin/lock` — picks random painting from `~/Pictures/wallpapers/lock/`, symlinks to `/tmp/hyprlock-wallpaper.jpg`, launches hyprlock
- Password input: centered, hidden until keypress, Tokyo Night color scheme (cyan border, dark input field)
- TTY escape hatch: Ctrl+Alt+F2 for virtual console, `killall hyprlock`, Ctrl+Alt+F1 to return

### Wallpaper collection structure:
```
~/Pictures/
├── monet/                    # source files (4 paintings)
├── van-gogh/                 # source files (15 paintings)
├── warhol/                   # wallpaper downloads (19 images, uncurated)
├── basquiat/                 # wallpaper downloads (19 images, uncurated)
├── haring/                   # wallpaper downloads (18 images, uncurated)
└── wallpapers/
    └── lock/                 # symlinks to monet/ and van-gogh/ — this is what the lock script reads
```
To add/remove paintings from lock rotation: add/remove symlinks in `~/Pictures/wallpapers/lock/` (not the source files in artist dirs).

## Kitty Config (~/.config/kitty/kitty.conf) — not in dotfiles repo

Current settings:
```
font_size 18
map ctrl+c copy_or_interrupt
map ctrl+v paste_from_clipboard
dynamic_background_opacity yes
background_opacity 0.85
map ctrl+shift+a set_background_opacity +0.05
map ctrl+shift+z set_background_opacity -0.05
map ctrl+shift+backspace set_background_opacity default
include current-theme.conf
```

Theme is set via `kitty +kitten themes` interactive picker, saved to `~/.config/kitty/current-theme.conf`. Saved themes in `~/.config/kitty/themes/`: Tokyo Night, Catppuccin Frappé, Rosé Pine.

## Known Issues

- **Dolphin file associations broken:** Double-clicking images in Dolphin shows "select program" popup every time. Root cause is xdg-desktop-portal integration on non-Plasma Hyprland. The XDG_CURRENT_DESKTOP typo was fixed — may resolve after a full reboot. Workaround: use `imv ~/Pictures/folder/` or `gwenview ~/Pictures/folder/` from terminal.
- **test.sh has pre-existing bug:** `((PASS++))` returns exit code 1 when PASS is 0, and `set -e` kills the script on the first test. Not related to any config changes.

## TODO — Not Yet Done

### High Priority
1. **Hyprpaper config** — create ~/.config/hypr/hyprpaper.conf, add to autostart. Random wallpaper script for desktop background.
2. **Install mako** — `sudo pacman -S mako`. It's in the autostart block but was never installed.
3. **Random kitty theme script** — ~/.local/bin/kitty-random that picks from ~/.config/kitty/themes/ on each new terminal launch. Replace kitty with kitty-random in Hyprland keybind/autostart.
4. **Warhol high-res art** — Space Fruit and Endangered Species series. Not available via museum APIs (copyrighted). Save manually from Sotheby's auction pages using browser inspect/download.
5. **Curate downloaded art** — browse ~/Pictures/warhol/, basquiat/, haring/ with `imv` and delete unwanted images. Symlink keepers into lock/ if desired.
6. **Fix Dolphin file associations** — reboot first (portal fix may resolve it). If not, investigate xdg-desktop-portal-gtk as fallback portal.

### Medium Priority
7. **Waybar customization** — modules, sizing (currently too small), styling with CSS.
8. **waypaper** — install from AUR (`yay -S waypaper`) for GUI wallpaper picker.
9. **Hyprland keybinds reference** — ~/.local/bin/keybinds script showing all custom keybinds.
10. **Add blueman-applet to autostart** — Bluetooth tray icon.

### Lower Priority
11. **i3/X11 session setup** — i3 is installed but not configured. Secondary session for learning X11 paradigm.
12. **CERN USB (Ventoy)** — reformat the 60GB USB with Ventoy for multi-ISO boot tool. Name TBD (brainstorming physics/CMS/arc themed names).
13. **Ubuntu GRUB** — boot into Ubuntu, edit /etc/default/grub to make its GRUB menu visible, run sudo update-grub.
14. **Spotify** — `sudo pacman -S spotify-launcher`.
15. **Fix test.sh bug** — `((PASS++))` fails on first call due to `set -e`. Change to `(( ++PASS ))` or `PASS=$((PASS + 1))`.

### Done
- ~~Lock screen~~ — hyprlock with random wallpaper via ~/.local/bin/lock
- ~~Wallpaper collection~~ — 19 Monet/Van Gogh paintings from AIC, Met Museum, Wikimedia Commons
- ~~Keybinds help~~ — `keybindings` and `aliases` shell aliases
- ~~Bluetooth~~ — Logitech Pebble + NuPhy Air75 paired
- ~~Dotfiles stow packages~~ — decided to keep repo portable (shell/vim/git only); desktop configs stay local
- ~~XDG_CURRENT_DESKTOP typo~~ — fixed DEKSTOP → DESKTOP in hyprland.lua autostart

## Nicky's Preferences

- Warm, enthusiastic collaboration — lean into creative decisions like naming and theming
- Art lover: pop art (Basquiat, Haring, Warhol), impressionists (Van Gogh, Monet, Degas, Renoir), Picasso. Has a Basquiat-esque tattoo. Frequents Art Institute of Chicago, MoMA NYC, SFMOMA.
- Vim user (not neovim) — wants portable .vimrc across machines including lxplus
- Machine names follow an emotional theme: love (Arch), Happy (Ubuntu), Windows TBD
- Physics background — CERN/CMS connections, visits to CERN, lxplus SSH access
- Prefers Ctrl+C/V for copy/paste everywhere (no Shift)
- Don't be dismissive about fun stuff — naming, theming, aesthetics matter
- Dotfiles repo = portable configs only. Machine-specific desktop configs stay local.
