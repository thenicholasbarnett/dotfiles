# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

Shell dotfiles for two platforms: macOS (zsh) and CERN lxplus (bash). Organized as GNU stow packages — each top-level folder (`bash/`, `git/`) mirrors `$HOME`.

## Commands

```bash
./install.sh          # symlink everything (uses stow if available, manual fallback)
./test.sh             # validate structure, syntax, aliases, functions, and stow layout
```

No build step. After editing any `.sh` file, test with `./test.sh` and verify syntax with `bash -n <file>` (or `zsh -n` for files with zsh-only syntax like `prof_prompt.sh` and `aliases_common.sh`).

## Architecture

**Stow packages:** `bash/.bashrc` maps to `~/.bashrc`, `shell/.config/shell/` maps to `~/.config/shell/`, `zsh/.zshrc` maps to `~/.zshrc`, `git/.gitconfig` maps to `~/.gitconfig`. The `shell` package contains aliases and prompts shared by both shells. Both rc files source everything via two glob loops (one for `aliases/*.sh`, one for `prompts/*.sh`). The prompts loop explicitly skips `bear_prompt.sh`, `wild_prompt.sh`, and `prof_prompt.sh` so only `prompt_active.sh` and `prompt_utils.sh` load at startup. If `stow` is not available (e.g. lxplus), `install.sh` falls back to manual symlinks.

**Prompt system:** `prompt_active.sh` sets a plain default (lamemode). The three fancy prompts (`bear_prompt.sh`, `wild_prompt.sh`, `prof_prompt.sh`) are sourced on-demand via the `prompt` function (e.g. `prompt bear`, `prompt wild`, `prompt prof`, `prompt random`, `prompt lame`) defined in `aliases_common.sh` (in the `shell` package). Each prompt file must work in both bash and zsh — they use `ZSH_VERSION` guards for shell-specific hooks (`PROMPT_COMMAND` vs `precmd`/`zle`).

**Platform guards:** `aliases_lxplus.sh` and `aliases_mac.sh` bail out early on the wrong platform, so all files can be symlinked everywhere.

## Key Constraints

- All prompt and alias files must parse cleanly in both `bash -n` and the target shell. Files with zsh-only syntax (like `precmd()` or `zle`) must guard those blocks behind `[ -n "$ZSH_VERSION" ]`.
- No hardcoded `/Users/` or `/home/` paths — the test suite enforces portability.
- The `prompt lame` case must unset all state variables for every prompt mode to allow clean switching.
- Bear and wild prompt face pools use weighted case statements; `_BEAR_POOL_SIZE` / `_WILD_POOL_SIZE` constants must match the number of case entries. The test suite validates this.
- `install.sh` must work without `stow` (manual symlink fallback for lxplus/AFS).
