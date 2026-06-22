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

**Stow packages:** `bash/.bashrc` maps to `~/.bashrc`, `bash/.inputrc` maps to `~/.inputrc`, `shell/.config/shell/` maps to `~/.config/shell/`, `zsh/.zshrc` maps to `~/.zshrc`, `git/.gitconfig` maps to `~/.gitconfig`, `vim/.vimrc` maps to `~/.vimrc`, `tmux/.tmux.conf` maps to `~/.tmux.conf`, `reference-txt/reference-txt/` maps to `~/reference-txt/`. The `shell` package contains aliases and prompts shared by both shells. Both rc files source everything via two glob loops (one for `aliases/*.sh`, one for `prompts/*.sh`). The prompts loop explicitly skips `bear_prompt.sh`, `wild_prompt.sh`, `prof_prompt.sh`, and `starship_prompt.sh` so only `prompt_active.sh` and `prompt_utils.sh` load at startup. If `stow` is not available (e.g. lxplus), `install.sh` falls back to manual symlinks.

**Prompt system:** `prompt_active.sh` captures the system default PS1 into `_ORIG_PS1` at startup (with fallbacks to `%m%# ` for zsh and `\u@\h \w \$ ` for bash if PS1 is unset). The four fancy prompts (`bear_prompt.sh`, `wild_prompt.sh`, `prof_prompt.sh`, `starship_prompt.sh`) are sourced on-demand via the `prompt` function (e.g. `prompt bear`, `prompt wild`, `prompt prof`, `prompt starship`, `prompt random`, `prompt lame`) defined in `aliases_common.sh` (in the `shell` package). `prompt lame` restores `_ORIG_PS1` so it returns to whatever the machine's default prompt was. Each prompt file must work in both bash and zsh — they use `ZSH_VERSION` guards for shell-specific hooks (`PROMPT_COMMAND` vs `precmd`/`zle`). `starship_prompt.sh` gracefully errors if starship is not installed. On Arch, `zshrc.local` runs `eval "$(starship init zsh)"` to make the starship pure preset the default prompt (overrides `prompt_active.sh`); other machines still get the basic PS1.

**Tmux config:** `tmux/.tmux.conf` provides a portable tmux setup — Ctrl+Space prefix, vim-style pane navigation (`h/j/k/l`), vi copy mode, sane splits (`|` and `-`), mouse support, 50k scrollback, and a minimal status bar. Uses `screen-256color` for compatibility with lxplus8 (tmux 2.7). No plugins or external dependencies — pure tmux config that works on any tmux 2.4+.

**Reference sheets:** The `help` function in `aliases_common.sh` lists and displays `*-reference.txt` files from `$REFERENCE_SHEETS_DIR` (defaults to `~/reference-txt/`). On Arch, arch-love sets this variable to `~/arch-love/reference-txt` in `zshrc.local` so all sheets are read directly from that repo. On other machines, the `reference-txt` stow package installs `shell-reference.txt`, `vim-reference.txt`, and `tmux-reference.txt` to `~/reference-txt/` as portable fallbacks.

**Platform aliases:** Alias files are split by context. `aliases_common.sh` loads everywhere. `aliases_lxplus.sh` loads only on lxplus (CERN tools, node-hopping). `aliases_not_lxplus.sh` loads on all non-lxplus machines (SSH into lxplus, `lxp`/`lxplus` aliases, `command_not_found_handle/handler`). `aliases_mac.sh` and `aliases_arch.sh` load only on their respective platforms (macOS-only and Arch-only tools). All platform files have guards that bail out early on the wrong platform, so all files can be symlinked everywhere.

**Sourcing order:** Files are sourced alphabetically by glob. `prompt_active.sh` loads before `prompt_utils.sh`, so `_ORIG_PS1` capture must live in `prompt_active.sh` (not `prompt_utils.sh`).

## Key Constraints

- All prompt and alias files must parse cleanly in both `bash -n` and the target shell. Files with zsh-only syntax (like `precmd()` or `zle`) must guard those blocks behind `[ -n "$ZSH_VERSION" ]`.
- No hardcoded `/Users/` or `/home/` paths — the test suite enforces portability.
- The `prompt lame` case must restore `_ORIG_PS1` and unset all state variables for every prompt mode to allow clean switching.
- Bear and wild prompt face pools use weighted case statements; `_BEAR_POOL_SIZE` / `_WILD_POOL_SIZE` constants must match the number of case entries. The test suite validates this.
- `install.sh` must work without `stow` (manual symlink fallback for lxplus/AFS).

## Companion Repo

Machine-specific desktop configs (Hyprland, kitty, waybar, neovim, helper scripts) live in [arch-love](https://github.com/thenicholasbarnett/arch-love). That repo has its own CLAUDE.md with hardware specs, Hyprland Lua gotchas, keybinds, known issues, and TODOs. The bridge between the two repos is `~/.zshrc.local` — arch-love installs it, and this repo's `.zshrc` sources it for machine-local config.

This repo only tracks portable configs that work across all machines. Don't add Hyprland, kitty, waybar, or nvim configs here.

## Nicky's Preferences

- Warm, enthusiastic collaboration — lean into creative decisions like naming and theming
- Art lover: pop art (Basquiat, Haring, Warhol), impressionists (Van Gogh, Monet, Degas, Renoir), Picasso
- Vim user on remote machines (lxplus) — portable .vimrc. Also using neovim locally on Arch.
- Machine names follow an emotional theme: love (Arch), Happy (Ubuntu), Windows TBD
- Physics background — CERN/CMS connections, lxplus SSH access
- Prefers Ctrl+C/V for copy/paste everywhere (no Shift)
- Don't be dismissive about fun stuff — naming, theming, aesthetics matter
