# dotfiles

Personal configs for three machines: an **Linux** desktop, a **MacBook**, and **LXPLUS** (shared login service at [lxplus.web.cern.ch](https://lxplus.web.cern.ch/)). One repo — clone it, run install, done.

## Quick start

```bash
git clone git@github.com:thenicholasbarnett/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install.sh                    # auto-detects your machine
./<machine>/install-tools.sh    # install packages (pacman / brew / static binaries)
source ~/.zshrc                 # or source ~/.bashrc on LXPLUS
```

`install.sh` detects the machine (Arch → arch, darwin → mac, `*.cern.ch` → lxplus) and stows the right packages. On LXPLUS where stow isn't available, it falls back to manual symlinks. Existing dotfiles are backed up to `<file>.bak`. All install scripts are idempotent — safe to re-run.

## Structure

```
~/.dotfiles/
│
│  ── Shared (all machines) ────────────────────────────
├── bash/               ~/.bashrc, ~/.inputrc
├── zsh/                ~/.zshrc
├── aliases/            ~/.config/shell/aliases/
├── git/                ~/.gitconfig
├── vim/                ~/.vimrc
├── tmux/               ~/.tmux.conf
├── neovim/             ~/.config/nvim/init.lua
├── starship/           ~/.config/starship/starship.toml
├── kitty/              ~/.config/kitty/kitty.conf + kitty-random, kitty-cycle-theme
├── ssh/                ~/.ssh/config (lxp/lxplus, GitHub, GitLab, UIC hosts)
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

<details>
<summary>How stow works</summary>

Each top-level directory is a stow package that mirrors `$HOME`. Stow creates symlinks so edits to `~/.config/kitty/kitty.conf` are actually editing the file in the repo — no copy step, changes are version-controlled automatically.

```
kitty/.config/kitty/kitty.conf  →  symlink at ~/.config/kitty/kitty.conf
arch/.config/hypr/hyprland.lua  →  symlink at ~/.config/hypr/hyprland.lua
arch/.local/bin/lock            →  symlink at ~/.local/bin/lock
```

The idea is that each machine stows only the packages it needs. Shared packages (shell, git, vim, etc.) go everywhere. The `kitty/` package is shared between Arch and Mac — the same config and scripts work on both, with platform detection where behavior differs. Machine-specific packages (`arch/`, `mac/`, `lxplus/`) layer on top for things like desktop environment configs, local shell setup, and platform-specific tools. `install.sh` handles this automatically, but you can also stow individual packages manually.

</details>

### What gets stowed where

| Machine | Packages |
| :-: | - |
| **All** | bash, zsh, aliases, git, vim, tmux, neovim, starship, ssh |
| **Arch + Mac** | kitty (skipped on LXPLUS — no GUI) |
| **Arch only** | arch (Hyprland, waybar, wofi, mako, eww, scripts) |
| **Per machine** | arch/.zshrc.local, mac/.zshrc.local, or lxplus/.bashrc.local |

## Shell setup

Both `.bashrc` and `.zshrc` source the shared aliases from the `aliases/` package:
- **Aliases** — `~/.config/shell/aliases/*.sh` (platform-specific files have guards that bail out on the wrong machine)

Starship is initialized directly in `.zshrc` (Mac and Arch). On LXPLUS, it's initialized in `.bashrc.local` after `~/.local/bin` is added to PATH.

Machine-local config at the end: `.zshrc` sources `~/.zshrc.local`, `.bashrc` sources `~/.bashrc.local`.

### Aliases

<details>
<summary>Universal</summary>

| Alias | Command |
|:-:|---|
| `ll` | `ls -lah` |
| `la` | `ls -A` |
| `..` / `...` / `....` | `cd ..` / `cd ../..` / `cd ../../..` |
| `cp` / `mv` / `rm` | safer defaults (`-iv`) |
| `path` | print `$PATH` one entry per line |

</details>

<details>
<summary>Git</summary>

| Alias | Command |
|:-:|---|
| `gs` | `git status` |
| `gp` | `git push` |
| `gl` | `git log --oneline --graph --decorate` |
| `gb` | `git branch` |
| `gd` | `git diff` |
| `ga` | `git add` |
| `gc` | `git commit -m` |

</details>

<details>
<summary>Tmux</summary>

| Alias | Command |
|:-:|---|
| `tt <name>` | create or attach to session |
| `td <name>` | kill session |
| `ts` | list sessions |
| `tmux-scratch` | auto-named (`scratch`/`scratch0`/`scratch1`/...) throwaway session on its own socket, self-destructs on detach. Optionally pass a conf file to test: `tmux-scratch ~/some.conf` |

</details>

<details>
<summary>head/tail</summary>

`h` and `t` default to 20 lines. Type a number directly for a custom count:

| You type | Expands to |
|:-:|---|
| `h file.txt` | `head -n 20 file.txt` |
| `t file.log` | `tail -n 20 file.log` |
| `h50 file.cpp` | `head -n 50 file.cpp` |
| `t100 file.log` | `tail -n 100 file.log` |

</details>

<details>
<summary>Kitty screen copy (Arch only)</summary>

Copy terminal screen lines to clipboard without touching the mouse. Uses `kitty @ get-text` + `wl-copy`.

| You type | What it does |
|:-:|---|
| `k` | copy last 10 screen lines to clipboard |
| `k 15` or `k15` | copy last 15 screen lines |
| `k 15 10` | copy screen lines 15 to 10 from bottom |
| `kn` | show last 20 lines numbered (kitty overlay) |
| `kn 40` | show last 40 lines numbered (kitty overlay) |

Use `kn` to see line numbers (opens in an overlay — press `q` to close), then `k <from> <to>` to copy a range. If `kn` was the last command, `k` uses the snapshot from when `kn` ran so line numbers match exactly.

</details>

<details>
<summary>LXPLUS SSH</summary>

`lxp` and `lxplus` are interchangeable. Works from any machine:

| You type | On Arch / Mac | On LXPLUS |
|:-:|:-:|:-:|
| `lxp` or `lxplus` | `ssh nbarnett@lxplus.cern.ch` | `ssh lxplus` |
| `lxp8` or `lxplus8` | `ssh nbarnett@lxplus8.cern.ch` | `ssh lxplus8` |
| `lxp813` or `lxplus813` | `ssh nbarnett@lxplus813.cern.ch` | `ssh lxplus813` |

Any number works — handled via `command_not_found_handle` (bash) / `command_not_found_handler` (zsh).

`lxp` is also an SSH config host (in the `ssh/` package), so it works with `scp`, `rsync`, `sftp`, etc. — not just interactive SSH. Numbered variants (`lxp813`) are aliases only.

</details>

<details>
<summary>LXPLUS only</summary>

| Alias | What |
|:-:|---|
| `voms` | init grid proxy (192h) |
| `scrab` | source CRAB3 |
| `cs` | `crab status` |
| `work` | cd to AFS work area |
| `group` | cd to EOS group storage |
| `cq` | `condor_q` |
| `lxq` | print current node hostname |

</details>

<details>
<summary>macOS only</summary>

| Alias | What |
|:-:|---|
| `code` | open VS Code |
| `brewup` | `brew update && upgrade && cleanup` |
| `showfiles` / `hidefiles` | toggle Finder hidden files |
| `pbc` / `pbp` | clipboard copy / paste |

</details>

## Tools

<details>
<summary>Starship</summary>

Config: `starship/.config/starship/starship.toml` — based on the pure preset.

Shows: username, hostname, directory, git branch/status, command duration, python virtualenv. Purple `❯` prompt (red on error, green `❮` in vim mode).

`scan_timeout = 100` for slow AFS filesystems on LXPLUS. Python module scanning disabled (`detect_extensions = []`, `detect_files = []`) to avoid unnecessary delays.

The config lives at `~/.config/starship/starship.toml` (not the default path), so `STARSHIP_CONFIG` is exported in each machine's local config.

</details>

<details>
<summary>Kitty</summary>

- Random theme + font on each new window via `kitty-random`
- Cycle theme on the focused window via `kitty-cycle-theme` (Super+Shift+Return)
- Themes: Tokyo Night, Catppuccin Frappe, Gruvbox Dark Soft, Rose Pine (+ Kanagawa, Catppuccin Latte for special use)
- Fonts: JetBrainsMono or FiraCode Nerd Font Mono (randomly picked)
- Ctrl+C/V for copy/paste, Ctrl+Shift+A/Z for opacity
- Ctrl+Shift+H — open scrollback in neovim (ANSI codes stripped)
- Ctrl+Shift+P — highlight file paths for one-key copy
- Consecutive windows never get the same theme
- Background opacity 0.85 (adjustable live)
- Works on both Arch and Mac — on Arch, Hyprland handles Super keybindings; on Mac, kitty handles them directly (Super = Cmd)

</details>

<details>
<summary>Neovim</summary>

- Leader: space bar
- Random colorscheme on launch (catppuccin frappe, gruvbox dark soft, rose-pine, tokyonight night) — never repeats the same theme twice in a row
- Plugins via lazy.nvim: telescope (Space+ff/fg/fb), treesitter
- Custom keymaps: s = select (visual), c = copy (yank), v = paste
- System clipboard integration (`unnamedplus`)

</details>

<details>
<summary>Tmux</summary>

Prefix: **Ctrl+a** (not the default Ctrl+B)

| Key | Action |
|:-:|---|
| `\\` | horizontal split (current path) |
| `-` | vertical split (current path) |
| `h` / `j` / `k` / `l` | pane navigation (vim-style) |
| `H` / `J` / `K` / `L` | pane resizing (repeatable) |
| `Enter` | enter copy mode |
| `v` (in copy mode) | begin selection |
| `y` (in copy mode) | copy selection |
| `r` | reload `~/.tmux.conf` |
| `R` | reload the plugin-sandbox `.tmux.test.conf` |
| `p` / `P` / `_` | pomodoro toggle / cancel / skip |
| `C-w` | toggle the weather readout in the status bar (geolocates off IP, no hardcoded city) |
| `w` | toggle weather units °C/°F, forces an immediate re-fetch |
| `C-d` | toggle the whole date segment |
| `D` | toggle just the day-of-week within the date segment |
| `C-t` | toggle the clock |
| `C-s` | toggle peacock — colors the status bar + active pane border based on a hash of the session name, off by default. Rename a session (`prefix $`) to get a new color |
| `S` | toggle the Red Hat status bar theme (cyan bar, red active window) — on by default the first time the tmux server starts fresh |
| `C-a` (double-tap) | forward a literal `C-a` through to a nested tmux session (e.g. tmux started over ssh on lxplus, from inside a local tmux session) |

Mouse support, 50k scrollback, windows start at 1. Pomodoro/weather/peacock are wired in manually (git-clone-if-missing + `run`), no plugin manager. `~/.dotfiles/tmux/.tmux.test.conf` is a separate, unstowed sandbox config (TPM + more plugins) for trying things out before they land here — see `CLAUDE.md` for how to launch it.

**Known issue:** a genuinely nested tmux session's own status bar (not just the double-tap case above, but actually running a second tmux inside the first) can corrupt once its pane fills and scrolls — the status row isn't exempted from scrolling the way it normally would be. No fix found yet; see `CLAUDE.md` for what's been ruled out. Workaround: avoid nesting a full tmux session inside another for now.

</details>

<details>
<summary>Vim</summary>

Portable `.vimrc` — works on any machine with vim (no plugins required). Used on remote machines where neovim isn't available.

</details>

## Machine setup

<details>
<summary>Arch</summary>

Full Hyprland desktop environment. `arch/install-tools.sh` installs everything via pacman + yay: Hyprland, waybar, wofi, kitty, mako, hyprlock, pipewire, bluez, fonts, CLI tools, media tools, and AUR packages.

The `arch/` package includes:
- **Hyprland** — Lua config (not .conf), hyprlock
- **Waybar** — config + CSS
- **Wofi** — app launcher config + glass pill CSS
- **Mako** — notification daemon config
- **Eww** — widgets (power menu, wallpaper picker)
- **13 scripts** — lock, video-wallpaper, border-colors, power-menu, kitty-random, and more

#### Keybindings

| Key | Action |
|:-:|---|
| Super + Enter | open kitty (random theme) |
| Super + Shift + Enter | cycle kitty theme |
| Super + X | close window |
| Super + Space | wofi app launcher |
| Super + Q | power menu (logout, suspend, reboot, shutdown) |
| Super + Ctrl + L | lock screen |
| Super + F | launch Firefox |
| Super + D | file manager |
| Super + M | mousepad (toggle) |
| Super + Shift + M | Spotify (toggle) |
| Super + V | toggle floating |
| Super + Shift + V | clipboard history |
| Super + H / J / K / L | move focus (vim-style) |
| Super + Ctrl + H / J / K / L | resize window (hold to repeat) |
| Super + arrow keys | move focus |
| Super + Ctrl + arrow keys | resize window |
| Super + 1–0 | switch workspace |
| Super + Shift + 1–0 | move window to workspace |
| Super + W | next video wallpaper |
| Super + Shift + W | pick video wallpaper |
| Super + A | toggle wallpaper audio |
| Super + S | screenshot (select region) |
| Super + Shift + S | screenshot (full screen) |
| Super + drag | move floating window |
| Super + right-drag | resize floating window |

</details>

<details>
<summary>Mac</summary>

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

</details>

<details>
<summary>LXPLUS</summary>

[LXPLUS](https://lxplus.web.cern.ch/) is a shared interactive login service providing access to a large computing cluster. See the [LXPLUS documentation](https://lxplusdoc.web.cern.ch/) for more details.

```bash
cd ~/.dotfiles && ./install.sh && ./lxplus/install-tools.sh
source ~/.bashrc
```

Uses bash (not zsh). No sudo — `install-tools.sh` downloads static binaries (neovim appimage, ripgrep, zoxide, yazi) to `~/.local/bin/`. Skips already-installed tools. AFS quota ~10GB, check with `fs quota`.

Initialization order in `.bashrc.local` matters: PATH first, then starship, then zoxide last (zoxide must be the final hook on `cd`).

</details>

## Art collection

`pictures/warhol/` travels with the repo — not stowed, just along for the ride.

<details>
<summary>Endangered Species (12)</summary>

| # | Work |
|:-:|---|
| 1 | African Elephant |
| 2 | Bald Eagle |
| 3 | Bighorn Ram |
| 4 | Black Rhinoceros |
| 5 | Giant Panda |
| 6 | Grevy's Zebra |
| 7 | Orangutan |
| 8 | Pine Barrens Tree Frog |
| 9 | San Francisco Silverspot Butterfly |
| 10 | Sea Turtle |
| 11 | Siberian Tiger |
| 12 | Portfolio cover |

</details>

<details>
<summary>Space Fruit (10)</summary>

| # | Work |
|:-:|---|
| 1 | Apples |
| 2 | Cantaloupes I |
| 3 | Cantaloupes II |
| 4 | Cantaloupes II (variant) |
| 5 | Lemons |
| 6 | Oranges |
| 7 | Peaches |
| 8 | Pears |
| 9 | Watermelon |
| 10 | Portfolio cover |

</details>

<details>
<summary>Grapes (7)</summary>

Seven screenprints from the 1979 Grapes series — numbered 01 through 07.

</details>

## Testing

```bash
./test.sh    # 190+ checks: file structure, syntax, aliases, stow layout, portability
```

Validates: stow package structure, shell syntax (`bash -n` / `zsh -n`), no hardcoded paths, alias guards, and more.

## Updating

```bash
cd ~/.dotfiles && git pull    # symlinks point into repo, changes take effect immediately
```

On LXPLUS, also re-run `./install.sh` (re-creates manual symlinks) and `source ~/.bashrc`.
