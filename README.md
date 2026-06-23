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

### Prompts

```bash
prompt bear       # reactive bear with rolling face, color, position
prompt wild       # 90-face rotating cast (bears, cats, kaomoji)
prompt prof       # clean transient prompt (directory above, pink >)
prompt starship   # starship (requires binary)
prompt random     # randomly pick one
prompt lame       # restore plain default
```

### Aliases

**Everywhere:** `ll`, `..`/`...`, `gs`/`gp`/`gl`/`gb`/`gd`/`ga`/`gc` (git), `tt`/`td`/`ts` (tmux), `prompt` switching

**lxplus:** `cms`, `voms`, `scrab`, `work`, `group`, `condorq`/`condorstat`

**macOS:** `code`, `brewup`, `showfiles`/`hidefiles`, `pbc`/`pbp`

**Not lxplus:** `lxp`/`lxplus` (SSH to CERN)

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

## Machine setup

### Arch (love)

Full Hyprland desktop environment. `arch/install-tools.sh` installs everything via pacman + yay: Hyprland, waybar, wofi, kitty, mako, hyprlock, pipewire, bluez, fonts, CLI tools, media tools, and AUR packages.

The `arch/` package includes:
- **Hyprland** — Lua config, hyprlock, hypridle, hyprpaper
- **Waybar** — config + CSS
- **Wofi** — app launcher config + glass pill CSS
- **Mako** — notification daemon config
- **Eww** — widgets (power menu, wallpaper picker)
- **14 scripts** — lock, video-wallpaper, border-colors, power-menu, ref, kitty-random, and more

Key bindings: Super+Enter (kitty), Super+X (close), Super+R/Space (wofi), Super+Ctrl+L (lock), Super+W (next wallpaper), Super+H/J/K/L (vim focus), Super+1-0 (workspaces).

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

Uses bash (not zsh). No sudo — `install-tools.sh` downloads static binaries (neovim, zoxide, yazi) to `~/.local/bin/`. Skips already-installed tools. AFS quota ~10GB, check with `fs quota`.

## Kitty

- Random theme + font on each new window via `kitty-random`
- Themes: Tokyo Night, Catppuccin Frappe, Gruvbox Dark Soft, Rose Pine (+ Kanagawa, Catppuccin Latte for special use)
- Fonts: JetBrainsMono or FiraCode Nerd Font Mono (randomly picked)
- Ctrl+C/V for copy/paste, Ctrl+Shift+A/Z for opacity, Ctrl+Shift+H for scrollback in neovim
- Consecutive windows never get the same theme

## Neovim

- Leader: space bar
- Random colorscheme on launch (catppuccin, gruvbox, rose-pine, tokyonight)
- Plugins via lazy.nvim: telescope (Space+ff/fg/fb), treesitter
- Custom keymaps: s=select, c=copy, v=paste

## Tmux

- Prefix: Ctrl+Space
- Splits: `|` horizontal, `-` vertical
- Pane nav: h/j/k/l (vim-style)
- Vi copy mode, mouse support, 50k scrollback

## Art collection

`pictures/warhol/` travels with the repo:
- **Endangered Species** (12) — Giant Panda, Siberian Tiger, Bald Eagle, etc.
- **Space Fruit** (10) — Apples, Lemons, Oranges, Peaches, etc.
- **Grapes** (7)

## Testing

```bash
./test.sh    # 250+ checks: file structure, syntax, aliases, stow layout, portability
```

## Updating

```bash
cd ~/.dotfiles && git pull    # symlinks point into repo, changes take effect immediately
```
