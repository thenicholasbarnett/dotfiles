# dotfiles

Personal configs for three machines: **love** (Arch Linux + Hyprland), a **MacBook**, and **lxplus** (CERN shared login). One repo — clone it, run install, done.

## Quick start

```bash
git clone git@github.com:thenicholasbarnett/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install.sh                    # auto-detects your machine
./<machine>/install-tools.sh    # install packages (pacman / brew / static binaries)
source ~/.zshrc                 # or source ~/.bashrc on lxplus
```

`install.sh` detects the machine (hostname `love` → arch, darwin → mac, `*.cern.ch` → lxplus) and stows the right packages. On lxplus where stow isn't available, it falls back to manual symlinks. Existing dotfiles are backed up to `<file>.bak`. All install scripts are idempotent — safe to re-run.

## Structure

```
~/.dotfiles/
│
│  ── Shared (all machines) ────────────────────────────
├── bash/               ~/.bashrc, ~/.inputrc
├── zsh/                ~/.zshrc
├── shell/              ~/.config/shell/{aliases,prompts}/
├── git/                ~/.gitconfig
├── vim/                ~/.vimrc
├── tmux/               ~/.tmux.conf
├── neovim/             ~/.config/nvim/init.lua
├── starship/           ~/.config/starship/starship.toml
├── kitty/              ~/.config/kitty/kitty.conf + ~/.local/bin/kitty-random
├── txt/                ~/reference/ (reference sheets for help command)
│
│  ── Machine-specific ─────────────────────────────────
├── arch/               Hyprland, waybar, wofi, mako, eww, hyprlock,
│                       14 desktop scripts, .zshrc.local, install-tools.sh
├── mac/                .zshrc.local, install-tools.sh
├── lxplus/             .bashrc.local, install-tools.sh
│
│  ── Other ────────────────────────────────────────────
├── pictures/           Warhol art collection (not stowed)
├── install.sh          Machine-detecting installer
└── test.sh             Validates everything (250+ tests)
```

### How stow works

Each top-level directory is a stow package that mirrors `$HOME`. Stow creates symlinks so edits to `~/.config/kitty/kitty.conf` are actually editing the file in the repo — no copy step, changes are version-controlled automatically.

```
kitty/.config/kitty/kitty.conf  →  symlink at ~/.config/kitty/kitty.conf
arch/.config/hypr/hyprland.lua  →  symlink at ~/.config/hypr/hyprland.lua
arch/.local/bin/lock            →  symlink at ~/.local/bin/lock
```

### What gets stowed where

| Machine | Packages |
|---|---|
| **All** | bash, zsh, shell, git, vim, tmux, neovim, starship, txt |
| **Arch + Mac** | kitty (skipped on lxplus — no GUI) |
| **Arch only** | arch (Hyprland, waybar, wofi, mako, eww, scripts) |
| **Per machine** | arch/.zshrc.local, mac/.zshrc.local, or lxplus/.bashrc.local |

## Shell setup

Both `.bashrc` and `.zshrc` source the same shared config from the `shell/` package:
- **Aliases** — `~/.config/shell/aliases/*.sh` (platform-specific files have guards that bail out on the wrong machine)
- **Prompts** — `~/.config/shell/prompts/*.sh` (fancy prompts loaded on demand)

Machine-local config at the end: `.zshrc` sources `~/.zshrc.local`, `.bashrc` sources `~/.bashrc.local`.

### Aliases

**Everywhere:** `ll`, `..`/`...`/`....`, `gs`/`gp`/`gl`/`gb`/`gd`/`ga`/`gc` (git), `tt`/`td`/`ts` (tmux), `prompt` switching, `help` reference sheets

**Head/tail shortcuts** — type the number directly, no space:
```bash
t50 file.log     # tail -n 50 file.log
h20 file.cpp     # head -n 20 file.cpp
```

**lxplus SSH** — `lxp` and `lxplus` are interchangeable, works from any machine:
```bash
lxp              # ssh to lxplus (load balancer picks a node)
lxp8             # ssh to lxplus8
lxplus813        # ssh to lxplus813 (any number works)
```
On arch/mac this connects as `nbarnett@lxplus[N].cern.ch`. On lxplus it uses the short hostname (`ssh lxplus[N]`).

**lxplus:** `cms`, `voms`, `scrab` (CMS environment), `work`/`group` (directory shortcuts), `condorq`/`condorstat` (HTCondor), `lxq` (show current node)

**macOS:** `code` (VS Code), `brewup` (brew update+upgrade+cleanup), `showfiles`/`hidefiles` (Finder hidden files), `pbc`/`pbp` (clipboard)

### Prompts

```bash
prompt bear       # reactive bear with rolling face, color, position
prompt wild       # 90-face rotating cast (bears, cats, kaomoji)
prompt prof       # clean transient prompt (directory above, pink >)
prompt starship   # starship (requires binary)
prompt random     # randomly pick one
prompt lame       # restore plain default
```

Starship is the default on Arch (initialized in `.zshrc.local`). On lxplus it activates via `.bashrc.local`. On Mac you can switch with `prompt starship`.

## Reference sheets

```bash
help s    # shell
help v    # vim
help t    # tmux
help n    # neovim
help a    # aliases
help c    # claude
help k    # keybindings (auto-detects: Hyprland on arch, macOS on mac)
```

## Starship

Config: `starship/.config/starship/starship.toml` — based on the pure preset.

Shows: username, hostname, directory, git branch/status, command duration, python virtualenv. Purple `❯` prompt (red on error, green `❮` in vim mode).

`scan_timeout = 100` for slow AFS filesystems on lxplus. Python module scanning disabled (`detect_extensions = []`, `detect_files = []`) to avoid unnecessary delays.

The config lives at `~/.config/starship/starship.toml` (not the default path), so `STARSHIP_CONFIG` is exported in each machine's local config.

## Kitty

- Random theme + font on each new window via `kitty-random`
- Themes: Tokyo Night, Catppuccin Frappe, Gruvbox Dark Soft, Rose Pine (+ Kanagawa, Catppuccin Latte for special use)
- Fonts: JetBrainsMono or FiraCode Nerd Font Mono (randomly picked)
- Ctrl+C/V for copy/paste, Ctrl+Shift+A/Z for opacity
- Ctrl+Shift+H — open scrollback in neovim (ANSI codes stripped)
- Ctrl+Shift+P — highlight file paths for one-key copy
- Consecutive windows never get the same theme
- Background opacity 0.85 (adjustable live)

## Neovim

- Leader: space bar
- Random colorscheme on launch (catppuccin frappe, gruvbox dark soft, rose-pine, tokyonight night)
- Plugins via lazy.nvim: telescope (Space+ff/fg/fb), treesitter
- Custom keymaps: s = select (visual), c = copy (yank), v = paste
- System clipboard integration (`unnamedplus`)

## Tmux

- Prefix: **Ctrl+Space** (not the default Ctrl+B)
- `|` horizontal split, `-` vertical split (opens in current path)
- `h`/`j`/`k`/`l` pane navigation (vim-style)
- `H`/`J`/`K`/`L` pane resizing (repeatable)
- Vi copy mode (Enter to start, v to select, y to copy)
- Mouse support, 50k scrollback, windows start at 1

Quick aliases:
```bash
tt myproject     # create or attach to session "myproject"
td myproject     # kill session "myproject"
ts               # list sessions
```

## Vim

Portable `.vimrc` — works on any machine with vim (no plugins required). Used on remote machines where neovim isn't available.

## Machine setup

### Arch (love)

Full Hyprland desktop environment. `arch/install-tools.sh` installs everything via pacman + yay: Hyprland, waybar, wofi, kitty, mako, hyprlock, pipewire, bluez, fonts, CLI tools, media tools, and AUR packages.

The `arch/` package includes:
- **Hyprland** — Lua config (not .conf), hyprlock
- **Waybar** — config + CSS
- **Wofi** — app launcher config + glass pill CSS
- **Mako** — notification daemon config
- **Eww** — widgets (power menu, wallpaper picker)
- **14 scripts** — lock, video-wallpaper, border-colors, power-menu, ref, kitty-random, and more

Key bindings: Super+Enter (kitty), Super+X (close), Super+Space (wofi), Super+Ctrl+L (lock), Super+W (next wallpaper), Super+A (toggle wallpaper audio), Super+H/J/K/L (vim focus), Super+Ctrl+H/J/K/L (resize), Super+1-0 (workspaces), Super+Q (power menu).

### Mac

```bash
# Install Homebrew first
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

cd ~/.dotfiles && ./install.sh && ./mac/install-tools.sh
```

After install:
- `brew install --cask kitty` — terminal
- `brew install --cask font-jetbrains-mono-nerd-font font-fira-code-nerd-font` — fonts for kitty + neovim
- `kitty +kitten themes` — download themes (Tokyo Night, Catppuccin Frappe, Gruvbox Dark Soft, Rose Pine)
- `ssh-keygen -t ed25519` — SSH key for GitHub

### lxplus (CERN)

```bash
cd ~/.dotfiles && ./install.sh && ./lxplus/install-tools.sh
source ~/.bashrc
```

Uses bash (not zsh). No sudo — `install-tools.sh` downloads static binaries (neovim appimage, zoxide, yazi) to `~/.local/bin/`. Skips already-installed tools. AFS quota ~10GB, check with `fs quota`.

Initialization order in `.bashrc.local` matters: PATH first, then starship, then zoxide last (zoxide must be the final hook on `cd`).

## Art collection

`pictures/warhol/` travels with the repo:
- **Endangered Species** (12) — Giant Panda, Siberian Tiger, Bald Eagle, etc.
- **Space Fruit** (10) — Apples, Lemons, Oranges, Peaches, etc.
- **Grapes** (7)

## Testing

```bash
./test.sh    # 250+ checks: file structure, syntax, aliases, stow layout, portability
```

Validates: stow package structure, shell syntax (`bash -n` / `zsh -n`), no hardcoded paths, alias guards, prompt state management, reference sheet presence, and more.

## Updating

```bash
cd ~/.dotfiles && git pull    # symlinks point into repo, changes take effect immediately
```

On lxplus, also re-run `./install.sh` (re-creates manual symlinks) and `source ~/.bashrc`.
