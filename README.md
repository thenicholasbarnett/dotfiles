# dotfiles

Shell, editor, terminal, and desktop configs for three machines: Arch Linux (Hyprland), macOS, and CERN lxplus. One repo — clone it, run install, done.

## Quick start

```bash
git clone git@github.com:thenicholasbarnett/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install.sh                    # auto-detects your machine
./<machine>/install-tools.sh    # optional: install CLI tools (neovim, zoxide, yazi, etc.)
source ~/.bashrc                # or source ~/.zshrc
```

`install.sh` detects the machine (hostname `love` → arch, darwin → mac, `*.cern.ch` → lxplus) and stows the right packages. On lxplus where stow isn't available, it falls back to manual symlinks. Existing dotfiles are backed up to `<file>.bak`.

## What's inside

### Shared packages (all machines)

| Package | Installs to | What |
|---|---|---|
| `bash` | `~/.bashrc`, `~/.inputrc` | Bash config, readline |
| `zsh` | `~/.zshrc` | Zsh config |
| `shell` | `~/.config/shell/` | Shared aliases + prompt system (works in both shells) |
| `git` | `~/.gitconfig` | Git aliases, editor, defaults |
| `vim` | `~/.vimrc` | Portable vim config |
| `tmux` | `~/.tmux.conf` | Tmux config (Ctrl+Space prefix, vim nav, 50k scrollback) |
| `neovim` | `~/.config/nvim/` | Neovim with lazy.nvim, telescope, treesitter |
| `starship` | `~/.config/starship/` | Starship prompt (pure preset) |
| `kitty` | `~/.config/kitty/`, `~/.local/bin/kitty-random` | Kitty terminal + random theme/font on launch (skipped on lxplus) |
| `reference-txt` | `~/reference-txt/` | Reference sheets for the `help` command |

### Machine-specific packages

| Package | What's in it |
|---|---|
| `arch/` | Hyprland (Lua config), waybar, wofi, mako, eww, hyprlock, 14 desktop scripts, `.zshrc.local`, `install-tools.sh` (pacman) |
| `mac/` | `.zshrc.local` (homebrew, zoxide, starship, fzf), `install-tools.sh` (brew) |
| `lxplus/` | `.bashrc.local` (PATH, nvim fallback, zoxide, starship), `install-tools.sh` (downloads static binaries) |

### Also included

| Item | What |
|---|---|
| `pictures/warhol/` | Warhol art collection (Endangered Species, Space Fruit, Grapes) |
| `install.sh` | Machine-detecting installer (stow or manual symlinks) |
| `test.sh` | Validates structure, syntax, aliases, stow layout (253 tests) |

## Prompts

New shells start with the system default prompt. Switch anytime:

```bash
prompt bear       # reactive bear with rolling face, color, position
prompt wild       # 90-face rotating cast (bears, cats, kaomoji)
prompt prof       # clean transient prompt (directory above, pink >)
prompt starship   # starship cross-shell prompt (requires starship binary)
prompt random     # randomly pick one
prompt lame       # back to plain default
```

## Reference sheets

```bash
help s    # shell shortcuts
help v    # vim
help t    # tmux
help n    # neovim
help a    # aliases
help c    # claude
help k    # keybindings (auto-detects: Hyprland on arch, macOS on mac)
```

## Aliases

**Everywhere:** `ll`, `..`/`...`, `gs`/`gp`/`gl`/`gb`/`gd`/`ga`/`gc` (git), `tt`/`td`/`ts` (tmux), `prompt` switching, `t50`/`h20` (tail/head with any number)

**lxplus:** `cms`, `voms`, `scrab`, `work`, `group`, `condorq`, `condorstat`

**macOS:** `code`, `brewup`, `showfiles`/`hidefiles`, `pbc`/`pbp`

**Not lxplus:** `lxp`/`lxplus` (SSH to CERN), `lxp813` (specific node)

Platform-specific alias files have guards that bail out on the wrong machine — all files are stowed everywhere, only the relevant ones run.

## Testing

```bash
./test.sh
```

Checks file structure, shell syntax (`bash -n` / `zsh -n`), alias definitions, function definitions, prompt face pool sizes, stow package layout, git/vim/tmux config, portability (no hardcoded paths), and more.

## Updating

```bash
cd ~/.dotfiles && git pull
```

Symlinks point into the repo — no re-stowing needed after pulling.
