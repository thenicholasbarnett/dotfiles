# CLAUDE.md

Dotfiles for three machines: **love** (Arch Linux), a MacBook, and **lxplus** (CERN shared login). Organized as GNU stow packages — each top-level folder mirrors `$HOME`. One repo, one `./install.sh`, machine detection picks the right packages.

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
| `kitty` | `~/.config/kitty/kitty.conf`, `~/.local/bin/kitty-random` | Kitty terminal + random theme script (skipped on lxplus) |
| `reference-txt` | `~/reference-txt/` | Reference sheets for `help` command |

### Machine-specific packages

| Package | Stows to | What |
|---|---|---|
| `arch` | `~/.zshrc.local`, `~/.config/{hypr,waybar,wofi,mako,eww}/`, `~/.local/bin/` | Hyprland, waybar, wofi, mako, eww, 14 desktop scripts, zshrc.local |
| `mac` | `~/.zshrc.local` | Homebrew PATH, zoxide, starship, fzf |
| `lxplus` | `~/.bashrc.local` | ~/.local/bin PATH, nvim fallback, zoxide, starship |

Each machine package also has `install-tools.sh` (not stowed — excluded by `.stow-local-ignore`) for installing binaries: pacman on arch, brew on mac, curl for static binaries on lxplus.

### Other contents

- `pictures/warhol/` — Warhol art collection (Endangered Species, Space Fruit, Grapes). Not stowed, travels with the repo.
- `install.sh` — machine detection + stow (or manual symlink fallback for lxplus/AFS)
- `test.sh` — validates everything (253 tests)

## Shell architecture

Both `.bashrc` and `.zshrc` source the shared `shell/` package via glob loops over `~/.config/shell/aliases/*.sh` and `~/.config/shell/prompts/*.sh`. The sourcing loop skips individual prompt files (bear, wild, prof, starship) so only `prompt_active.sh` and `prompt_utils.sh` load at startup. Fancy prompts activate on demand via `prompt bear/wild/prof/starship/random/lame`.

Machine-local config is sourced at the end: `.zshrc` sources `~/.zshrc.local`, `.bashrc` sources `~/.bashrc.local`.

**Platform aliases:** All alias files live in the shared `shell/` package. Each platform-specific file has a guard that bails out on the wrong machine — `aliases_arch.sh` exits if not hostname "love", `aliases_lxplus.sh` exits if not `*.cern.ch`, etc. All files get stowed everywhere, only the relevant ones execute.

**Sourcing order:** Files source alphabetically by glob. `prompt_active.sh` loads before `prompt_utils.sh`, so `_ORIG_PS1` capture lives in `prompt_active.sh`.

## Reference sheets

The `help` function (in `aliases_common.sh`) reads `*-reference.txt` from `$REFERENCE_SHEETS_DIR` (defaults to `~/reference-txt/`, overridden to `~/arch-love/reference-txt` on arch via zshrc.local).

| Sheet | Shortcut |
|---|---|
| `shell-reference.txt` | `help s` |
| `vim-reference.txt` | `help v` |
| `tmux-reference.txt` | `help t` |
| `neovim-reference.txt` | `help n` |
| `alias-reference.txt` | `help a` |
| `claude-reference.txt` | `help c` |
| `keybindings-arch-reference.txt` | `help k` (auto-detected on arch) |
| `keybindings-mac-reference.txt` | `help k` (auto-detected on mac) |

On lxplus, `help k` prints a message pointing to `help v`, `help t`, `help s` instead.

## Key constraints

- All prompt and alias files must parse in both `bash -n` and the target shell. Zsh-only syntax (like `precmd()` or `zle`) must be behind `[ -n "$ZSH_VERSION" ]` guards.
- No hardcoded `/Users/` or `/home/` paths — test suite enforces portability.
- Shell scripts use `#!/bin/bash` (not zsh).
- `prompt lame` must restore `_ORIG_PS1` and unset all state for every prompt mode.
- Bear and wild prompt face pools use weighted case statements; pool size constants must match case entry counts.
- `install.sh` must work without `stow` (manual symlink fallback for lxplus/AFS).
- lxplus uses bash (not zsh) — machine-local config is `.bashrc.local` there.

## Companion repo

The [arch-love](https://github.com/thenicholasbarnett/arch-love) repo is the original source for arch-specific configs. Everything has been copied into the `arch/` package here. arch-love is being phased out — this repo is the single source of truth going forward.
