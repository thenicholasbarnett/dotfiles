# CLAUDE.md

Dotfiles for three machines: **love** (Arch Linux), a **MacBook**, and **lxplus** (CERN shared login). Organized as GNU stow packages — each top-level folder mirrors `$HOME`. One repo, one `./install.sh`, machine detection picks the right packages.

**Per-machine stow principle:** Each machine stows only the packages it needs. Shared packages go everywhere, `kitty/` is shared between Arch and Mac (skipped on lxplus), and machine-specific packages (`arch/`, `mac/`, `lxplus/`) layer on local config. When adding new functionality, decide whether it belongs in a shared package (works cross-platform) or a machine-specific one. Scripts in shared packages must handle platform differences internally (e.g. `kitty-cycle-theme` detects Hyprland vs kitty-native).

## Commands

```bash
./install.sh          # auto-detect machine, stow everything (or manual symlinks on lxplus)
./install.sh arch     # force a specific machine
./install.sh lxplus
./install.sh none     # shared packages only
./test.sh             # validate structure, syntax, aliases, stow layout
```

No build step. After editing any `.sh` file, test with `./test.sh` and verify syntax with `bash -n <file>` (or `zsh -n` for files with zsh-only syntax like `prof_prompt.sh` and `aliases_common.sh`).

## Architecture

### Shared packages (all machines)

| Package | Stows to | What |
|---|---|---|
| `bash` | `~/.bashrc`, `~/.inputrc` | Bash config, readline |
| `zsh` | `~/.zshrc` | Zsh config |
| `shell` | `~/.config/shell/{aliases,prompts}/` | Shared aliases + prompt system (both shells) |
| `git` | `~/.gitconfig` | Git config |
| `vim` | `~/.vimrc` | Vim config (portable) |
| `tmux` | `~/.tmux.conf` | Tmux config (Ctrl+Space prefix) |
| `neovim` | `~/.config/nvim/` | Neovim (lazy.nvim, telescope, treesitter) |
| `starship` | `~/.config/starship/starship.toml` | Starship prompt (pure preset) |
| `kitty` | `~/.config/kitty/kitty.conf`, `~/.local/bin/{kitty-random,kitty-cycle-theme}` | Kitty terminal + random theme on new windows + cycle theme on focused window (skipped on lxplus) |
| `txt` | `~/reference/` | Reference sheets for `help` command |
| `ssh` | `~/.ssh/config` | Full SSH config: `lxp`/`lxplus` → lxplus.cern.ch, GitHub, GitLab, UIC hosts |

### Machine-specific packages

| Package | Stows to | What |
|---|---|---|
| `arch` | `~/.zshrc.local`, `~/.config/{hypr,waybar,wofi,mako,eww}/`, `~/.local/bin/` | Hyprland, waybar, wofi, mako, eww, 14 desktop scripts, zshrc.local, full system packages via install-tools.sh |
| `mac` | `~/.zshrc.local` | Homebrew PATH, zoxide, fzf, CLI tools via install-tools.sh (brew) |
| `lxplus` | `~/.bashrc.local` | ~/.local/bin PATH, nvim fallback, starship, zoxide, static binaries via install-tools.sh |

Each machine package has `install-tools.sh` (not stowed — excluded by `.stow-local-ignore`). All three scripts are idempotent: pacman uses `--needed`, brew skips installed packages, lxplus checks for existing binaries.

### Other contents

- `pictures/warhol/` — Warhol art collection (Endangered Species, Space Fruit, Grapes). Not stowed, travels with the repo.
- `install.sh` — machine detection + stow (or manual symlink fallback for lxplus/AFS)
- `test.sh` — validates everything (250+ tests)

## Shell architecture

Both `.bashrc` and `.zshrc` source the shared `shell/` package via glob loops over `~/.config/shell/aliases/*.sh` and `~/.config/shell/prompts/*.sh`. The sourcing loop skips individual prompt files (bear, wild, prof, starship) so only `prompt_active.sh` and `prompt_utils.sh` load at startup. `prompt_active.sh` defaults to starship (sources `starship_prompt.sh` if starship is available, lame mode fallback). It also sets `STARSHIP_CONFIG` if the config exists at the non-default path. Switch prompts on demand via `prompt bear/wild/prof/starship/random/lame`.

Machine-local config is sourced at the end: `.zshrc` sources `~/.zshrc.local`, `.bashrc` sources `~/.bashrc.local`.

**Platform aliases:** All alias files live in the shared `shell/` package. Each platform-specific file has a guard that bails out on the wrong machine — `aliases_arch.sh` exits if not hostname "love", `aliases_lxplus.sh` exits if not `*.cern.ch`, `aliases_not_lxplus.sh` exits if on lxplus. All files get stowed everywhere, only the relevant ones execute.

**Sourcing order:** Files source alphabetically by glob. `prompt_active.sh` loads before `prompt_utils.sh`, so `_ORIG_PS1` capture lives in `prompt_active.sh`.

**Cross-shell compatibility:** Alias and prompt files must parse in both bash and zsh. Zsh-only syntax must be behind `[ -n "$ZSH_VERSION" ]` guards. Regex captures use `${BASH_REMATCH[N]:-${match[N]}}` to work in both shells (see `_ht_cmd` and `_lxp_ssh`).

### Alias files

| File | Guard | What |
|---|---|---|
| `aliases_common.sh` | none | Navigation, git, tmux, `help`, `prompt`, `_ht_cmd` (head/tail), `kk`/`_kk_cmd` (command copy), `_clip` (clipboard helper) |
| `aliases_arch.sh` | `/etc/arch-release` | `k`/`kn` (kitty screen copy), `_kitty_copy_cmd` |
| `aliases_mac.sh` | `$OSTYPE == darwin*` | `code`, `brewup`, `showfiles`/`hidefiles`, `pbc`/`pbp` |
| `aliases_lxplus.sh` | `hostname =~ lxplus` | CMS env (`voms`, `scrab`), dir shortcuts (`work`, `group`), condor/crab (`cq`, `cs`), `lxp`/`lxplus` (node SSH), `lxq` |
| `aliases_not_lxplus.sh` | not on lxplus | `lxp`/`lxplus` (SSH to CERN), `_lxp_ssh` for numbered nodes |

### lxplus SSH shortcuts

`lxp` and `lxplus` are interchangeable. Works on all three machines:

| You type | On arch/mac | On lxplus |
|---|---|---|
| `lxp` or `lxplus` | `ssh nbarnett@lxplus.cern.ch` | `ssh lxplus` |
| `lxp8` or `lxplus8` | `ssh nbarnett@lxplus8.cern.ch` | `ssh lxplus8` |
| `lxp813` or `lxplus813` | `ssh nbarnett@lxplus813.cern.ch` | `ssh lxplus813` |

Numbered variants (any digits) work via `command_not_found_handle` (bash) / `command_not_found_handler` (zsh) — no space needed.

`lxp` and `lxplus` are also defined as SSH config hosts (in the `ssh/` package), so they work with `scp lxp:/path/file .`, `rsync`, `sftp`, etc. Numbered variants (`lxp813`) are shell-only.

### command_not_found handlers

Both `aliases_lxplus.sh` and `aliases_not_lxplus.sh` define `command_not_found_handle` (bash) and/or `command_not_found_handler` (zsh). These catch these patterns:
- **Head/tail shortcuts**: `h file.txt` → `head -n 20`, `t file.log` → `tail -n 20` (bare aliases); `h50`/`t50` with any number via `_ht_cmd`
- **Command copy**: `kk3` → copy 3rd last command to clipboard via `_kk_cmd` (Mac + Arch only, needs `wl-copy` or `pbcopy`)
- **Kitty screen copy**: `k15` → copy last 15 screen lines via `_kitty_copy_cmd` (Arch only, guarded with `type` check)
- **lxp/lxplus node SSH** via `_lxp_ssh`: `lxp813` → SSH to that node

## Starship config

Config: `starship/.config/starship/starship.toml` (pure preset style).

The config path is `~/.config/starship/starship.toml` (in a subdirectory, not the default `~/.config/starship.toml`), so `STARSHIP_CONFIG` must be exported. This is set in:
- `shell/.config/shell/prompts/prompt_active.sh` (for Mac and Arch via zsh)
- `lxplus/.bashrc.local` (for lxplus — starship isn't in PATH during prompt init, so lxplus handles it separately)

`scan_timeout = 100` is set at the top level to handle slow AFS filesystems on lxplus (default 30ms is too short).

Python module has `detect_extensions = []` and `detect_files = []` to skip scanning for Python files (avoids unnecessary delays on AFS).

## lxplus .bashrc.local

Initialization order matters:
1. PATH (`~/.local/bin`)
2. EDITOR/VISUAL (nvim if available, vim fallback)
3. `STARSHIP_CONFIG` + starship init
4. zoxide init (must be last — hooks into cd)

## Reference sheets

The `help` function (in `aliases_common.sh`) reads `*-reference.txt` from `$REFERENCE_SHEETS_DIR` (defaults to `~/reference/`).

| Sheet | Shortcut |
|---|---|
| `shell-reference.txt` | `help s` |
| `vim-reference.txt` | `help v` |
| `tmux-reference.txt` | `help t` |
| `neovim-reference.txt` | `help n` |
| `alias-reference.txt` | `help a` |
| `claude-reference.txt` | `help c` |
| `tools-reference.txt` | `help to` |
| `keybindings-arch-reference.txt` | `help k` (auto-detected on arch) |
| `keybindings-mac-reference.txt` | `help k` (auto-detected on mac) |

On lxplus, `help k` prints a message pointing to `help v`, `help t`, `help s` instead.

## Machine setup guides

### Arch (love)

`./arch/install-tools.sh` installs the full desktop stack via pacman + yay: Hyprland, waybar, wofi, kitty, mako, hyprlock, pipewire, bluez, fonts (JetBrainsMono + FiraCode Nerd Font), CLI tools (bat, ripgrep, fd, fzf, zoxide, starship, yazi, tmux, neovim), media tools (mpv, imv, ffmpeg, yt-dlp), and AUR packages (mpvpaper, bibata-cursor-theme, eww). See the Arch desktop details section below for hardware, Hyprland config, and scripts.

### Mac

```bash
# Install Homebrew first if needed
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

git clone git@github.com:thenicholasbarnett/dotfiles.git ~/.dotfiles
cd ~/.dotfiles && ./install.sh && ./mac/install-tools.sh
source ~/.zshrc
```

After install:
- **Kitty**: `brew install --cask kitty` then `kitty +kitten themes` to download themes (Tokyo Night, Catppuccin Frappe, Gruvbox Dark Soft, Rose Pine). kitty-random picks randomly per window.
- **Fonts**: `brew install --cask font-jetbrains-mono-nerd-font font-fira-code-nerd-font` — needed for kitty and neovim.
- **SSH key**: `ssh-keygen -t ed25519` → add to GitHub.
- **macOS defaults** (not yet scripted): key repeat (`defaults write -g KeyRepeat -int 2`), dock auto-hide, show file extensions.
- **.zshrc has a conda block** that auto-activates if Anaconda is installed at `~/anaconda3`.

### lxplus (CERN)

```bash
git clone git@github.com:thenicholasbarnett/dotfiles.git ~/.dotfiles
cd ~/.dotfiles && ./install.sh && ./lxplus/install-tools.sh
source ~/.bashrc
```

lxplus uses bash (not zsh). No sudo, no package manager — `install-tools.sh` downloads static binaries (neovim appimage, zoxide, yazi) to `~/.local/bin/`. Skips already-installed tools on re-run. AFS quota is ~10GB — check with `fs quota`.

**OS:** lxplus runs AlmaLinux (ABI-compatible with RHEL). `lxplus.cern.ch` points to lxplus9 (AlmaLinux 9). `lxplus8.cern.ch` is AlmaLinux 8.

**Be extremely careful with lxplus.** It is a shared, multi-user CERN environment — not a personal machine. The dotfiles deployed there must never cause login failures or interfere with other users. Specific rules:

- **Never run destructive commands** (`rm -rf`, recursive permission changes, mass file operations). Think twice before deleting anything.
- **Never modify files outside the home or work directories.** Stay inside `/afs/cern.ch/user/n/nbarnett/` and `/afs/cern.ch/work/n/nbarnett/`.
- **Test all shell config changes with `bash -n` before deploying.** A syntax error in `.bashrc` or `.bashrc.local` means you can't log in normally.
- **Don't fill the AFS quota** (~10GB home). When full, writes fail silently or shells break on login. Check with `fs quota`.
- **Don't run CPU-intensive processes on login nodes.** Heavy work goes through HTCondor or CRAB.
- **Don't touch grid certificates or proxy files** (`~/tmp/x509up_u164661`).
- **Don't touch EOS data** (`/eos/cms/store/group/phys_heavyions/nbarnett/`) — analysis output that took days of compute time.
- Keep the dotfiles footprint small. The goal is comfort, not heavy customization.

## Arch desktop details

The `arch/` package contains the full Hyprland desktop environment config. Key details:

- **Hyprland config**: `arch/.config/hypr/hyprland.lua` — Lua format, NOT .conf. See Lua gotchas below.
- **Monitor**: LG HDR WQHD 3840x2160 via HDMI-A-2
- **Peripherals**: NuPhy Air75 keyboard (BT, win/mac switch must be on Win), Logitech Pebble mouse (BT)
- **Login manager**: sddm
- **Cursor theme**: Bibata-Modern-Ice

### Hyprland Lua config gotchas

- Keybinds: `hl.bind(mainMod .. " + KEY", hl.dsp.exec_cmd("command"))` for external commands
- `hyprctl dispatch` does NOT work with Lua config — use `hyprctl eval 'hl.dsp...()'`
- `hyprctl keyword` also fails — use `hyprctl eval 'hl.config({...})'`
- Each autostart process needs its own `hl.exec_cmd()` line (no `&` chaining)
- `hl.dsp.window.resize()` requires `{ x = N, y = N, relative = true }` table format

### Desktop scripts (arch/.local/bin/)

| Script | What |
|---|---|
| `lock` | Random painting from ~/Pictures/wallpapers/lock/, launches hyprlock |
| `video-wallpaper` | Random video wallpaper, 5% crop, 45min rotation, Super+W skips |
| `wallpaper-audio-toggle` | Toggle video wallpaper audio via mpv IPC socket (Super+A) |
| `wallpaper-pick` | eww thumbnail picker for video wallpapers (Super+Shift+W) |
| `wallpaper-thumbs` | Generate thumbnail frames from videos for eww picker |
| `video-wallpaper-pick` | wofi picker alternative for video wallpapers |
| `video-wallpaper-pick-eww` | Helper for eww wallpaper picker (runs via setsid) |
| `border-colors` | Random border color on window focus via Hyprland IPC + socat |
| `kitty-random` | Random theme + font per new window, saves theme per-PID for cycle tracking (kitty/ package, shared) |
| `kitty-cycle-theme` | Cycle focused kitty window to a different random theme — detects Hyprland or kitty-native (kitty/ package, shared) |
| `mousepad-toggle` | Focus existing Mousepad or launch new one (Super+M) |
| `spotify-toggle` | Launch or focus Spotify (Super+Shift+M) |
| `power-menu` | eww pie menu: logout, suspend, reboot, shutdown (Super+Q) |
| `ref` | Floating kitty window with reference sheets (Catppuccin Latte theme) |
| `smart-suspend` | Smart suspend helper |
| `waybar-sensors` | Sensor data for waybar module |

## Key constraints

- All prompt and alias files must parse in both `bash -n` and the target shell. Zsh-only syntax must be behind `[ -n "$ZSH_VERSION" ]` guards.
- Regex captures must use `${BASH_REMATCH[N]:-${match[N]}}` for bash/zsh compatibility.
- No hardcoded `/Users/` or `/home/` paths — test suite enforces portability.
- Shell scripts use `#!/bin/bash` (not zsh).
- `prompt lame` must restore `_ORIG_PS1` and unset all state for every prompt mode.
- Bear and wild prompt face pools use weighted case statements; pool size constants must match case entry counts.
- `install.sh` must work without `stow` (manual symlink fallback for lxplus/AFS).
- lxplus uses bash (not zsh) — machine-local config is `.bashrc.local` there.
- `STARSHIP_CONFIG` must be exported in every machine-local config (config is in a subdirectory, not the default path).
- zoxide init must come after starship init in `.bashrc.local` / `.zshrc.local` (zoxide hooks into cd and must be last).

## Nicky's preferences

- Warm, enthusiastic collaboration — lean into creative decisions like naming and theming
- Art lover: pop art (Basquiat, Haring, Warhol), impressionists (Van Gogh, Monet, Degas, Renoir), Picasso
- Physics background — CERN/CMS, heavy ion physics, lxplus SSH access
- Vim user on remote machines, neovim locally
- Machine names follow an emotional theme: love (Arch), Happy (Ubuntu)
- Prefers Ctrl+C/V for copy/paste everywhere
- Aesthetics matter — naming, theming, and fun stuff are not dismissible
