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
- hyprpaper (v0.8.4 — wallpaper daemon, configured with native rotation)
- mako (notification daemon)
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

- spotify-launcher (Spotify client)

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
- `hyprctl dispatch` does NOT work with Lua config — use `hyprctl eval 'hl.dsp...()'` instead
- Window rule `size` field does not accept `{ w, h }` tables — needs investigation for correct syntax

### Currently in autostart block:
- kitty (terminal on login)
- hyprpaper
- waybar
- mako
- nm-applet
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
- Super + Shift + M — Spotify (launch or focus, via ~/.local/bin/spotify-toggle)
- Super + P — pseudo layout
- Super + J — toggle split (dwindle)
- Super + L — lock screen (via ~/.local/bin/lock → hyprlock)
- Super + W — next wallpaper (random from home pool)
- Super + S — screenshot (select region via slurp)
- Super + Shift + S — screenshot (full screen)
- Super + 1-0 — switch workspace
- Super + Shift + 1-0 — move window to workspace
- Super + arrow keys — move focus
- Super + Ctrl + arrow keys — resize window
- Super + drag — move floating window
- Super + right-drag — resize floating window
- Media keys (volume, brightness, playerctl) work while locked

All keybindings are documented in `~/keybindings.txt` (accessed via the `keybindings` shell alias), including Kitty terminal shortcuts.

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
├── van-gogh/                 # source files (15 paintings — was originally 15, kept in full)
├── warhol/                   # source files (29 images)
│   ├── endangered-species/   # 12 images
│   ├── grapes/               # 7 images
│   └── space-fruit/          # 10 images
└── wallpapers/
    ├── home/                 # symlinks for desktop rotation (hyprpaper reads this)
    │   ├── warhol-lemons.jpg
    │   ├── warhol-cantelopes.jpg
    │   ├── warhol-sea-turtle.jpg
    │   ├── warhol-siberian-tiger.jpg
    │   └── warhol-black-rhinoceros.jpg
    └── lock/                 # symlinks for lock screen (lock script reads this)
        ├── monet-poppy-field-giverny-1890.jpg
        ├── monet-water-lilies-1906.jpg
        ├── van-gogh-starry-night-1889.jpg
        ├── van-gogh-sunflowers-1887.jpg
        └── van-gogh-irises-1890.jpg
```
To add/remove paintings from rotation: add/remove symlinks in `~/Pictures/wallpapers/lock/` or `~/Pictures/wallpapers/home/` (not the source files in artist dirs).

The dotfiles repo also stores warhol source images at `pictures/warhol/` (not a stow package, just image storage).

## Hyprpaper Config (~/.config/hypr/hyprpaper.conf) — not in dotfiles repo

- `fit_mode = cover` — fills screen without distortion (crops excess to maintain aspect ratio)
- `timeout = 1800` — rotates wallpaper every 30 minutes
- `order = random` — random order through the pool
- `path = ~/Pictures/wallpapers/home` — reads all images (including symlinks) from the home wallpaper directory
- `ipc = on` — allows `hyprctl hyprpaper wallpaper "HDMI-A-2,/path"` for manual switching (Super + W keybind)
- hyprlock also uses cover scaling natively (no config needed)

## Screenshots

- Saved to `~/Pictures/screenshots/` with timestamp filenames (e.g. `20260620-221800.png`)
- Print — full screen capture via grim
- Super + Print — region/window select via grim + slurp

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
- **Spotify focus keybind (Super+Shift+M):** Launch works but focus-if-already-running doesn't switch to the Spotify workspace. The spotify-toggle script needs debugging — `hyprctl eval 'hl.dsp.window.focus()'` with class selector not behaving as expected.

## TODO — Not Yet Done

### High Priority
1. **Waybar customization** — modules, sizing (currently too small), styling with CSS. Browse JaKooLit/Hyprland-Dots, prasanthrangan/hyprdots, and Waybar wiki examples for inspiration.
2. **Cursor theme** — install Bibata (`yay -S bibata-cursor-theme`) or catppuccin-cursors, set via `hl.env("XCURSOR_THEME", "theme-name")` in hyprland.lua.
3. **Haring & Basquiat art** — wallpaper site downloads were low quality. Need to find better sources manually (Sotheby's, museum sites via browser).
4. **Fix Dolphin file associations** — reboot first (portal fix may resolve it). If not, investigate xdg-desktop-portal-gtk as fallback portal.

### Medium Priority
4. **Waybar customization** — modules, sizing (currently too small), styling with CSS.
5. **waypaper** — install from AUR (`yay -S waypaper`) for GUI wallpaper picker.
6. **Add blueman-applet to autostart** — Bluetooth tray icon.
7. **Crop wallpaper images** — some Warhol images need cropping to better fit 3840x2160. Use imagemagick: `magick input.jpg -gravity center -crop 3840x2160+0+0 +repage output.jpg`.

### Lower Priority
8. **Fix Spotify focus keybind** — Super+Shift+M launches but doesn't focus/switch-to when already running. Scratchpad approach also didn't work (XWayland rendering issue in special workspaces).
9. **i3/X11 session setup** — i3 is installed but not configured. Secondary session for learning X11 paradigm.
10. **CERN USB (Ventoy)** — reformat the 60GB USB with Ventoy for multi-ISO boot tool. Name TBD (brainstorming physics/CMS/arc themed names).
11. **Ubuntu GRUB** — boot into Ubuntu, edit /etc/default/grub to make its GRUB menu visible, run sudo update-grub.

### Done
- ~~Lock screen~~ — hyprlock with random wallpaper via ~/.local/bin/lock
- ~~Wallpaper collection~~ — Monet, Van Gogh, Warhol (Endangered Species, Space Fruit, Grapes)
- ~~Hyprpaper config~~ — cover mode, 30min random rotation, Super+W to skip
- ~~Install mako~~ — notification daemon installed and in autostart
- ~~Screenshots~~ — grim+slurp with Super+S (region) and Super+Shift+S (full), saved to ~/Pictures/screenshots/
- ~~Spotify~~ — installed via `spotify-launcher`, Super+Shift+M keybind (launch works, focus WIP)
- ~~Mako config~~ — scaled for 4K (450px wide, font 14, rounded corners, 8s timeout), default colors
- ~~Fix test.sh bug~~ — changed `((PASS++))` to `PASS=$((PASS + 1))`
- ~~Keybinds help~~ — `keybindings` alias → ~/keybindings.txt (includes Hyprland + Kitty shortcuts)
- ~~Bluetooth~~ — Logitech Pebble + NuPhy Air75 paired
- ~~Dotfiles stow packages~~ — decided to keep repo portable (shell/vim/git only); desktop configs stay local
- ~~XDG_CURRENT_DESKTOP typo~~ — fixed DEKSTOP → DESKTOP in hyprland.lua autostart
- ~~Autostart cleanup~~ — fixed duplicate hyprpaper, each process on its own exec_cmd line
- ~~Random kitty theme~~ — ~/.local/bin/kitty-random picks from Tokyo Night, Catppuccin Frappe, Rose Pine. Hyprland terminal variable updated to use it.

## Nicky's Preferences

- Warm, enthusiastic collaboration — lean into creative decisions like naming and theming
- Art lover: pop art (Basquiat, Haring, Warhol), impressionists (Van Gogh, Monet, Degas, Renoir), Picasso. Has a Basquiat-esque tattoo. Frequents Art Institute of Chicago, MoMA NYC, SFMOMA.
- Vim user (not neovim) — wants portable .vimrc across machines including lxplus
- Machine names follow an emotional theme: love (Arch), Happy (Ubuntu), Windows TBD
- Physics background — CERN/CMS connections, visits to CERN, lxplus SSH access
- Prefers Ctrl+C/V for copy/paste everywhere (no Shift)
- Don't be dismissive about fun stuff — naming, theming, aesthetics matter
- Dotfiles repo = portable configs only. Machine-specific desktop configs stay local.

## Helper Scripts (~/.local/bin/) — not in dotfiles repo

- `lock` — picks random lock wallpaper, symlinks to /tmp, launches hyprlock
- `kitty-random` — launches kitty with a random theme from ~/.config/kitty/themes/
- `spotify-toggle` — launches spotify-launcher or attempts to focus existing window (focus WIP)

## Hyprland Lua Config Gotchas

- `hyprctl dispatch <cmd> <args>` fails with Lua config — it tries to parse args as Lua. Use `hyprctl eval 'hl.dsp...()'` for runtime dispatches from scripts.
- `hyprctl hyprpaper wallpaper "MONITOR,/path"` still works (bypasses Lua parser).
- Window rule `size` and `move` fields: string format like `"1400 900"` didn't work either. Resize windows via eval or scripts instead.
- XWayland apps (like Spotify) don't render properly in special workspaces — they show as empty dark overlays. Use regular workspaces for XWayland apps instead.
- Autostart: each process needs its own `hl.exec_cmd()` line. Chaining with `&` (e.g. `waybar & mako`) causes duplicate processes.
