# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

Shell dotfiles for three platforms: macOS (zsh), CERN lxplus (bash), and Arch Linux (zsh). Organized as GNU stow packages — each top-level folder (`bash/`, `git/`) mirrors `$HOME`.

## Commands

```bash
./install.sh          # symlink everything (uses stow if available, manual fallback)
./test.sh             # validate structure, syntax, aliases, functions, and stow layout
```

No build step. After editing any `.sh` file, test with `./test.sh` and verify syntax with `bash -n <file>` (or `zsh -n` for files with zsh-only syntax like `prof_prompt.sh` and `aliases_common.sh`).

## Architecture

**Stow packages:** `bash/.bashrc` maps to `~/.bashrc`, `shell/.config/shell/` maps to `~/.config/shell/`, `zsh/.zshrc` maps to `~/.zshrc`, `git/.gitconfig` maps to `~/.gitconfig`, `kitty/.config/kitty/` maps to `~/.config/kitty/`, `hypr/.config/hypr/` maps to `~/.config/hypr/`, `waybar/.config/waybar/` maps to `~/.config/waybar/`, `swaylock/.config/swaylock/` maps to `~/.config/swaylock/`. The `shell` package contains aliases and prompts shared by both shells. Both rc files source everything via two glob loops (one for `aliases/*.sh`, one for `prompts/*.sh`). The prompts loop explicitly skips `bear_prompt.sh`, `wild_prompt.sh`, and `prof_prompt.sh` so only `prompt_active.sh` and `prompt_utils.sh` load at startup. If `stow` is not available (e.g. lxplus), `install.sh` falls back to manual symlinks.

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
- hyprland, wayland, xorg-xwayland
- waybar (status bar)
- mako (notifications)
- wofi (app launcher — bound to Super + D)
- kitty (terminal)
- hyprpaper (wallpaper daemon — installed, not yet configured)
- swaylock (lock screen — installed, not yet configured)
- polkit-gnome (auth agent)
- xdg-desktop-portal-hyprland, xdg-desktop-portal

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
- dolphin (file manager GUI), ranger (file manager terminal)
- mousepad (simple text editor)
- wl-clipboard (Wayland clipboard)
- bluez, bluez-utils, blueman (Bluetooth — installed and enabled, bluetooth.service running)
- nodejs, npm, claude-code
- yay (AUR helper — built from source)

### Bluetooth Devices
- Logitech Pebble mouse (D1:E8:07:97:23:77) — paired and trusted
- NuPhy Air75 keyboard — paired and trusted (set win/mac switch to win for Linux)

### SSH
- ed25519 key generated, added to GitHub
- Dotfiles cloned via SSH: git@github.com:thenicholasbarnett/dotfiles.git

## Hyprland Config

Config file: `~/.config/hypr/hyprland.lua` (Lua format, NOT .conf format)

Important syntax notes:
- Keybinds: `hl.bind(mainMod .. " + KEY", hl.dsp.exec_cmd("command"))` for external commands
- Built-in dispatchers: `hl.bind(mainMod .. " + C", hl.dsp.window.close())` style
- Autostart block: `hl.on("hyprland.start", function() ... end)` with `hl.exec_cmd("command")` inside
- Do NOT use .conf syntax like `exec-once =` or `bind =` — those will break the config

### Currently in autostart block:
- nm-applet
- waybar
- kitty (terminal on login)

### Still need to add to autostart:
- `/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1`
- `dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP`
- mako
- hyprpaper (once configured)
- blueman-applet

### Key bindings (check config for exact syntax):
- Super + Enter — open kitty
- Super + C — close window
- Super + Q — exit Hyprland
- Super + D — dolphin (file manager)
- Super + V — toggle floating window
- Super + R — wofi app launcher
- Super + M — mousepad
- Super + P — pseudo layout
- Super + J — toggle split (dwindle)
- Super + L — hyprlock (lock screen)
- Super + 1-0 — switch workspace
- Super + Shift + 1-0 — move window to workspace
- Super + drag — move floating window
- Super + right-drag — resize window

## Kitty Config (~/.config/kitty/kitty.conf)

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

Theme is set via `kitty +kitten themes` interactive picker, saved to `~/.config/kitty/current-theme.conf`.

## TODO — Not Yet Done

### High Priority
1. ~~**Lock screen**~~ — DONE. Switched from swaylock to hyprlock (ext-session-lock-v1 protocol). Config at ~/.config/hypr/hyprlock.conf, keybind Super + L via ~/.local/bin/lock wrapper that picks a random painting.
2. **Hyprpaper config** — create ~/.config/hypr/hyprpaper.conf, add to autostart.
3. ~~**Wallpaper collection**~~ — DONE (partial). Lock screen paintings in ~/Pictures/wallpapers/lock/ (symlinks to ~/Pictures/monet/ and ~/Pictures/van-gogh/). Warhol, Haring, Basquiat collections in ~/Pictures/ for browsing. Still want: Warhol Space Fruit and Endangered Species high-res (save manually from Sotheby's).
4. ~~**Random lock wallpaper**~~ — DONE. ~/.local/bin/lock picks a random painting from ~/Pictures/wallpapers/lock/ on each lock. Still need: hyprpaper random wallpaper for desktop.
5. **Random kitty theme script** — ~/.local/bin/kitty-random that picks from ~/.config/kitty/themes/ on each new terminal launch. Replace kitty with kitty-random in Hyprland keybind/autostart.
6. ~~**Keybinds help script**~~ — DONE. Claude Code keybindings: `keys` alias (~/claude-keybindings.txt). All aliases: `aliases` alias (~/aliases-reference.txt). Still want a Hyprland keybinds reference script at ~/.local/bin/keybinds.
7. ~~**Bluetooth mouse + keyboard**~~ — DONE. Logitech Pebble + NuPhy Air75 paired via bluetoothctl.
8. **Add missing items to Hyprland autostart** — mako (not installed yet!), hyprpaper, blueman-applet. polkit-gnome and dbus-update-activation-environment already in autostart (XDG_CURRENT_DESKTOP typo fixed).

### Medium Priority
9. **Waybar customization** — modules, sizing (currently too small), styling with CSS.
10. **waypaper** — install from AUR (`yay -S waypaper`) for GUI wallpaper picker.
11. ~~**Dotfiles expansion**~~ — DONE. kitty, hypr, waybar, swaylock added as stow packages. Spotify still needs installing (`sudo pacman -S spotify-launcher`).

### Lower Priority
12. **i3/X11 session setup** — i3 is installed but not configured. Secondary session for learning X11 paradigm.
13. **CERN USB (Ventoy)** — reformat the 60GB USB with Ventoy for multi-ISO boot tool. Name TBD (brainstorming physics/CMS/arc themed names).
14. **Ubuntu GRUB** — boot into Ubuntu, edit /etc/default/grub to make its GRUB menu visible, run sudo update-grub.

## Nicky's Preferences

- Warm, enthusiastic collaboration — lean into creative decisions like naming and theming
- Art lover: pop art (Basquiat, Haring, Warhol), impressionists (Van Gogh, Degas, Renoir), Picasso. Has a Basquiat-esque tattoo. Frequents Art Institute of Chicago, MoMA NYC, SFMOMA.
- Vim user (not neovim) — wants portable .vimrc across machines including lxplus
- Machine names follow an emotional theme: love (Arch), Happy (Ubuntu), Windows TBD
- Physics background — CERN/CMS connections, visits to CERN, lxplus SSH access
- Prefers Ctrl+C/V for copy/paste everywhere (no Shift)
- Don't be dismissive about fun stuff — naming, theming, aesthetics matter
