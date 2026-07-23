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

After stowing, `install.sh` asks (`[Y/n]`, defaults to yes on Enter) whether to also run the detected machine's `install-tools.sh` — not silently auto-run, since that can need `sudo` (arch: a full pacman pass + AUR builds) or hit the network (lxplus: static binary downloads), which would be a surprising side effect of "just re-stow my dotfiles." Answering no just prints the command to run it later. In a non-interactive context (`[ -t 0 ]` false, e.g. piped input, CI) it defaults to skipping rather than blocking on a `read` that'll never get input.

No build step. After editing any `.sh` file, test with `./test.sh` and verify syntax with `bash -n <file>` (or `zsh -n` for files with zsh-only syntax like `aliases_common.sh`).

## Architecture

### Shared packages (all machines)

| Package | Stows to | What |
|---|---|---|
| `bash` | `~/.bashrc`, `~/.inputrc` | Bash config, readline |
| `zsh` | `~/.zshrc` | Zsh config |
| `aliases` | `~/.config/shell/aliases/` | Shared aliases (all shells) |
| `git` | `~/.config/git/config`, `~/.config/git/ignore` | Git config + global gitignore (XDG) |
| `vim` | `~/.vimrc` | Vim config (portable) |
| `tmux` | `~/.tmux.conf`, `~/.local/bin/tmux-local` | Tmux config (C-a prefix) + preset-session launcher — see Tmux config section below |
| `neovim` | `~/.config/nvim/` | Neovim (lazy.nvim, telescope, treesitter) |
| `emacs` | `~/.emacs.d/init.el` | Emacs (package.el + MELPA, evil + evil-collection, vim-native keybindings — see Emacs config section below) |
| `starship` | `~/.config/starship/starship.toml` | Starship prompt (pure preset) |
| `kitty` | `~/.config/kitty/kitty.conf`, `~/.config/kitty/pass_ctrl_v.py`, `~/.local/bin/{kitty-random,kitty-cycle-theme}` | Kitty terminal + random theme on new windows + cycle theme on focused window (skipped on lxplus) |
| `ssh` | `~/.ssh/config` | Full SSH config: `lxp`/`lxplus` → lxplus.cern.ch, GitHub, GitLab, UIC hosts |

### Machine-specific packages

| Package | Stows to | What |
|---|---|---|
| `arch` | `~/.zshrc.local`, `~/.config/{hypr,waybar,wofi,mako,eww}/`, `~/.local/bin/` | Hyprland, waybar, wofi, mako, eww, 13 desktop scripts, zshrc.local, full system packages via install-tools.sh |
| `mac` | `~/.zshrc.local` | Homebrew PATH, zoxide, fzf, CLI tools via install-tools.sh (brew) |
| `lxplus` | `~/.bashrc.local` | ~/.local/bin PATH, nvim fallback, starship, zoxide, static binaries via install-tools.sh |

Each machine package has `install-tools.sh` (not stowed — excluded by `.stow-local-ignore`). All three scripts are idempotent: pacman uses `--needed`, brew skips installed packages, lxplus checks for existing binaries.

### Other contents

- `img/warhol/` — Warhol art collection (Endangered Species, Space Fruit, Grapes). Not stowed, travels with the repo.
- `install.sh` — machine detection + stow (or manual symlink fallback for lxplus/AFS)
- `test.sh` — validates everything (190+ tests)
- `CODE_STYLE.md` — Nicky's general coding-voice reference (spacing/braces, comment brevity, casts, no-AI-attribution). Not stowed; read directly before writing code in any repo. Referenced from the global `~/CLAUDE.md`.

## Shell architecture

Both `.bashrc` and `.zshrc` source the `aliases/` package via a glob loop over `~/.config/shell/aliases/*.sh`.

Starship is initialized directly in `.zshrc` (Mac and Arch). On lxplus, starship isn't in PATH when `.bashrc` runs (PATH is extended by `.bashrc.local`), so starship init lives in `.bashrc.local` instead.

Machine-local config is sourced near the end: `.zshrc` sources `~/.zshrc.local`, `.bashrc` sources `~/.bashrc.local`. In `.zshrc` specifically, `~/.zshrc.local` isn't the literal last thing anymore — `zsh-syntax-highlighting` sources after it, since upstream requires it be loaded after all other zle widgets/keybindings are set up, including anything `.zshrc.local` might add.

**zsh-autosuggestions / zsh-syntax-highlighting** (Mac + Arch only, not lxplus — bash there) are plugins, not managed through any framework (no Oh My Zsh) — just a couple of `for f in <candidate paths>; do [ -f "$f" ] && source "$f" && break; done` loops in `.zshrc`, matching the same glob-loop idiom already used for aliases/functions. Candidate paths cover Homebrew on both Apple Silicon (`/opt/homebrew/...`) and Intel (`/usr/local/...`) plus Arch's pacman path (`/usr/share/zsh/plugins/...`), so the same `.zshrc` works unmodified on both machines and silently no-ops if the packages aren't installed yet rather than erroring. Installed via `mac/install-tools.sh` (brew) and `arch/install-tools.sh` (pacman, both in the official `extra` repo, confirmed exact package names and file paths directly rather than assumed). Ordering matters: autosuggestions has no strict requirement, but syntax-highlighting must load last (after `.zshrc.local`) per upstream's own requirement.

**thefuck** (Mac + Arch, same reasoning as above) is wired in with `eval "$(thefuck --alias)"` plus a custom `[Esc][Esc]` zle widget (`fuck-command-line`) that sets the buffer to `fuck` and runs it — the exact same double-Esc trick Oh My Zsh's `sudo` plugin uses for its own binding, adapted here since thefuck itself has no built-in keybinding, just the plain `fuck` command. Both the alias and the keybinding are guarded behind `command -v thefuck` so they no-op cleanly if the package isn't installed yet. Placed before `.zshrc.local` and well before `zsh-syntax-highlighting`'s load (custom keybindings need to exist before that plugin loads, per its own requirement noted above). Double-Esc always replaces whatever's in the buffer with `fuck` rather than trying to toggle/preserve it — unlike `sudo`'s widget, which edits the current line in place, thefuck's whole job is correcting the *previous* command from history, so there's nothing meaningful to preserve from the current buffer. thefuck still shows its own confirmation prompt (enter/up/down/ctrl-c) before running anything corrected — the keybinding only saves typing `fuck` out, it doesn't skip the safety step.

**Platform aliases:** All alias files live in the shared `shell/` package. Each platform-specific file has a guard that bails out on the wrong machine — `aliases_arch.sh` exits if not hostname "love", `aliases_lxplus.sh` exits if not `*.cern.ch`, `aliases_not_lxplus.sh` exits if on lxplus. All files get stowed everywhere, only the relevant ones execute.

**Cross-shell compatibility:** Alias files must parse in both bash and zsh. Zsh-only syntax must be behind `[ -n "$ZSH_VERSION" ]` guards. Regex captures use `${BASH_REMATCH[N]:-${match[N]}}` to work in both shells (see `_ht_cmd` and `_lxp_ssh`).

### Alias files

| File | Guard | What |
|---|---|---|
| `aliases_common.sh` | none | Navigation, git, tmux (`tt`/`td`/`ts`, `tmux-scratch`), shell opts (HISTSIZE, CLICOLOR), `_ht_cmd` (head/tail) |
| `aliases_arch.sh` | `/etc/arch-release` | `k`/`kn` (kitty screen copy), `_kitty_copy_cmd` |
| `aliases_mac.sh` | `$OSTYPE == darwin*` | `code`, `brewup`, `showfiles`/`hidefiles`, `pbc`/`pbp` |
| `aliases_lxplus.sh` | `hostname =~ lxplus` | CMS env (`voms`, `scrab`), dir shortcuts (`work`, `group`), condor/crab (`cq`, `cs`, `crm`, `crma`), `lxp`/`lxplus` (node SSH), `lxq` |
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
- **Kitty screen copy**: `k15` → copy last 15 screen lines via `_kitty_copy_cmd` (Arch only, guarded with `type` check)
- **lxp/lxplus node SSH** via `_lxp_ssh`: `lxp813` → SSH to that node

## Tmux config

Four files in `tmux/`, split so editing the status bar and editing everything else never require looking at the same file:

- **`.tmux.conf`** (stowed to `~/.tmux.conf`) — production, daily-driver config, and the file to edit for anything that ISN'T the status bar: prefix (`C-a`, not tmux's default `C-b`), general options, splits, pane nav/resize, windows, copy mode, reload bindings. Its last line sources `.tmux.statusbar.conf`.
- **`.tmux.statusbar.conf`** (not stowed — sourced by `.tmux.conf`, never loaded standalone) — the file to edit for anything status-bar related: pomodoro/weather/cpu/battery plugin wiring (git-clone-if-missing + `run`/`run -b`, no plugin manager — deliberate, see below), all segment toggles, the `status-left`/`status-right` format strings, and the Red Hat theme-toggle binding.
- **`.tmux.test.conf`** (not stowed — sandbox only) — used to trial new plugins/bindings before promoting anything into production. Bootstraps TPM + declares plugins via `@plugin` lines. Launch it in an isolated session so it can't collide with a real one: `tmux -L test -f ~/.dotfiles/tmux/.tmux.test.conf new -s test`. Plugin management via `run`/`run -b` (no TPM) in the other three files is deliberate: TPM's own install/source scripts hardcode reading `~/.tmux.conf`/the XDG config path and have no concept of a custom `-f <conf>` session, so TPM cannot reliably manage plugins for anything except the one config it assumes is "the" config. Because of that limitation, `prefix I` (install) silently does nothing useful unless `~/.config/tmux/tmux.conf` is symlinked to this file (making TPM's hardcoded lookup find the right `@plugin` list) — remove the symlink after installing.
- **`.tmux.redhat-status.conf`** (not stowed — sourced dynamically by `.tmux.statusbar.conf`) — the default status bar theme (cyan bar, yellow inactive windows, red active window, all text black except the active window name — from [this Red Hat tmux intro](https://www.redhat.com/en/blog/introduction-tmux-linux)), toggled off with `prefix S`. Kept as a separate sourced file specifically so it's easy to open and hand-edit the colors directly without hunting through the rest of the config.
- **`.local/bin/tmux-local`** (stowed to `~/.local/bin/tmux-local`) — preset-session launcher. Attaches to the `local` session if it already exists; otherwise creates it with three windows: `local` (two panes, horizontal split via the `\\` binding), `claude` (one pane, runs `claude` on start), `lxplus` (one pane, runs `lxp` on start — split manually once logged in). Not wired into `.tmux.conf` itself; it's a standalone script, same pattern as `kitty-random`/`kitty-cycle-theme` in the `kitty/` package. Run it directly (`tmux-local`) or via `tt local` — the `tt` shell function (in `aliases_common.sh`) checks for a `tmux-<name>` script matching its argument and runs that if found, otherwise falls back to a plain `tmux new-session -A -D -s <name>`. Adding another preset later (e.g. `tmux-physics`) just means dropping a same-named script in `.local/bin/` — `tt physics` picks it up automatically.

**No hardcoded `~/.dotfiles` paths anywhere in `tmux/*.conf`** — `test.sh` enforces this. `.tmux.conf` and `.tmux.test.conf` (the two files tmux can load as an entry point) each open with `run-shell 'tmux set-environment -g TMUX_DOTFILES_DIR "$(dirname "$(readlink -f ~/.tmux.conf)")"'`, resolving the repo's actual `tmux/` directory at load time from wherever `~/.tmux.conf` (stow's symlink) really points — so the repo can be cloned anywhere, not just `~/.dotfiles`. Every subsequent cross-file reference (`bind r`/`bind R` reload, sourcing `.tmux.statusbar.conf`, `bind S` sourcing `.tmux.redhat-status.conf`) uses `$TMUX_DOTFILES_DIR` instead of a literal path. This has to go through `run-shell 'tmux source-file "$TMUX_DOTFILES_DIR/..."'` (real shell variable expansion) rather than tmux's own `#{}` format syntax — confirmed empirically that `#{}` does NOT get expanded in a `source-file` path argument, only `run-shell`'s actual shell command does, since `set-environment -g` variables are inherited by shell subprocesses tmux spawns. Plugin paths (`~/.tmux/plugins/...`) are intentionally NOT part of this — those live in a fixed, conventional location unrelated to wherever this repo itself is cloned, same as any other tmux setup.

The two loadable entry points keep the same reload convention: **`prefix r`** always reloads production `.tmux.conf` (which re-sources `.tmux.statusbar.conf` too), **`prefix R`** always reloads the test conf — same two bindings defined identically in both files, so the convention holds no matter which one a given session actually booted from.

Keybindings on top of tmux defaults: `\\` / `-` split panes (note the double backslash — a bare `\` in tmux's own config syntax escapes the next character instead of naming the key, so binding the literal backslash key requires `\\`), `h`/`j`/`k`/`l` pane nav, `H`/`J`/`K`/`L` resize (repeatable), `p`/`P`/`_` pomodoro toggle/cancel/skip.

**Nested sessions:** `bind C-a send-prefix` (in the Prefix section) is the nesting story — both an outer session and an inner one (e.g. tmux over ssh on lxplus, started from inside a local tmux session) share the same `C-a` prefix, so the outer session always intercepts `C-a` first. Double-tapping (`C-a C-a`) forwards the second `C-a` through as a literal keystroke, which the inner tmux then reads as its own prefix — so `C-a C-a <key>` drives the inner session for that one command (`C-a C-a d` to detach the inner session, `C-a C-a c` for a new window in it, etc.). Standard tmux idiom, not a custom scheme.

**`default-terminal` is `tmux-256color`, not `screen-256color`** — kept regardless of the known issue below, since it's tmux's own recommended default since 2.9 (`screen-256color`'s terminfo entry is the older, more conservative one, kept mainly for compatibility with actual GNU screen) and both machines are well past that version (Mac tmux 3.7b, lxplus tmux 3.2a).

**Known issue, unresolved: the *inner* status bar corrupts in a genuinely nested tmux session** (e.g. tmux started on lxplus over ssh, from inside a local tmux session/pane — the workflow in "Nested sessions" above). Symptom: the inner status line renders fine at first, but once the pane's content fills the screen and needs to scroll, the status row gets swept up the screen along with everything else instead of staying pinned at the bottom — it isn't being exempted from scrolling the way a real terminal's status line normally is (via a scroll region). Two theories were tested and ruled out by reproducing live on lxplus: a terminfo/capability gap (`default-terminal` — both `screen-256color` and `tmux-256color` are installed on lxplus, confirmed via `infocmp`, and switching made no difference) and a redraw-timing race (`status-interval` 1s vs 5s made no difference either, so it's back to 1s). Detaching/reattaching the inner session doesn't fix it. Current best understanding: the inner tmux's scroll-region protection for its own status row doesn't survive being one layer removed from a real terminal — the "terminal" it's drawing to is just another tmux pane relaying bytes, not something that necessarily honors an embedded scroll region the same way. No fix identified yet; not worth chasing further right now. Workaround: avoid nesting a full tmux session inside another for now (e.g. don't start a second tmux on lxplus from inside a local tmux pane). An unexplored option if this comes up again: turn the *inner* session's status bar off entirely (`set status off`) rather than try to fix the nesting — the outer session's status bar already shows enough context, and the inner one is the one fighting for scroll-region control.

**Status-right segment toggles** follow one convention: `C-<letter>` shows/hides a segment, a bare letter (where free) does a segment-specific action instead. `C-w` toggles the weather reading, `C-d` toggles the whole date segment, `C-t` toggles the clock; `w` (freed up since weather visibility moved to `C-w`) toggles the weather units between C° and F°, forcing an immediate re-fetch (resets `@weather-previous-update-time` to 0) instead of waiting out the normal 15-minute cache interval. `@weather_on`/`@date_on`/`@date_day_on`/`@time_on` and `@tmux-weather-units` all get reset to their defaults (on/on/on/on, `m`) on every `prefix r` reload, same as the pre-existing weather-toggle behavior — reloading isn't sticky (this is fine for these four since they're purely declarative `#{?@x_on,...}` conditionals with no side effect to desync, unlike the Red Hat theme toggle below). The date segment (`📅07/14 Tue`, format `%m/%d#{?@date_day_on, %a,}` — icon glued to the date, day-of-week trailing after a space) is pure tmux strftime, no network call, so it's cheap to leave on. `D` (plain, no modifier) independently toggles just the trailing day-of-week within the date segment, nested inside `@date_on`'s own conditional — `@date_on` off hides the whole thing regardless of `@date_day_on`. Each `#{?@x_on,...,}` segment carries its own trailing space so segments stay cleanly separated in whatever combination is toggled on, including all-off.

Clock lives in `status-left`, not `status-right` — it's meant to basically always be visible, and `status-left` doesn't get squeezed by narrow-terminal truncation the way `status-right` does. The CPU/RAM/battery block (see below) sits at the very end of `status-right`, closest to the right screen edge, still gated by its own `@time_on`-style permanence expectation even though it has no toggle key of its own yet.

**The status bar theme (Red Hat, `.tmux.redhat-status.conf`) is the default, not an opt-in** — `@redhat_status_on` tracks it: `"0"` means explicitly toggled off via `prefix S`, anything else (including empty, on a genuinely fresh server) means Red Hat is active. Unlike `@weather_on`/`@date_on`/`@time_on` above, this one applies a real styling side effect (`set-option`/`set-window-option`), not just a declarative conditional — so the theme has to be *reasserted* on every load, not merely defaulted once. The `if-shell` that does this in `.tmux.statusbar.conf` is unconditional on every source, including a plain `prefix r` reload; there's no separate always-on plain-white baseline sitting above it anymore; that used to be set unconditionally near the top of the file and silently reverted a running Red Hat theme back to white on every reload — the fix was deleting that line and making the theme-assertion `if-shell` the single source of truth for `status-style`/window-status styling, executed every time the file loads.

`status-style` is set without `-g` (session scope) — `bind S`'s off-branch and the auto-apply `if-shell`'s off-branch explicitly set it back to `"bg=default,fg=white"` rather than relying on `set-option -u` to reveal tmux's own compiled-in default, since that default isn't guaranteed to match this dotfiles repo's chosen white-on-default baseline. **`window-status-style`/`window-status-current-style` do NOT get the same treatment** — they're per-window options with only two tiers (per-window, global), not three like session options. Setting them without `-g` only ever touches whichever single window happened to be active at toggle time, leaving every other window unstyled (this actually shipped broken once — inactive windows silently stayed un-yellow). They're set with `-g` instead, and since there's no "layer beneath global" to reveal, toggling off explicitly restores the real default (`set-window-option -g window-status-current-style "fg=cyan,bold"`) rather than blindly unsetting, and `window-status-style` gets a true `-gu` unset since it has no non-default global baseline to preserve.

**CPU / RAM / battery** (`tmux-plugins/tmux-cpu`, `tmux-plugins/tmux-battery`, same git-clone-if-missing pattern as pomodoro/weather) live at the very end of `status-right`. Their scripts are called directly via `#(...)`, same as weather's `#(...)` call — neither plugin's own `.tmux` loader (`cpu.tmux`/`battery.tmux`) touches `status-right`/`pane-border-format`, only `status-left`/`status-right` placeholder substitution that this config doesn't use, so direct invocation is the only thing that actually works here. Battery uses `battery_icon_status.sh` specifically, not the plugin's own `battery_icon.sh` — the latter swaps to a tier-based charge-level bar glyph when discharging instead of a plain 🔋, which wasn't the wanted look; `battery_icon_status.sh` alone already returns 🔌 (charging/charged) or 🔋 (discharging) with no extra wiring needed.

**Graceful degradation on a narrow terminal** uses `#{client_width}` floors instead of relying on `status-right-length` truncation (which cuts from the *end* of the string — the CPU/RAM/battery block, being last, would be first to go, the opposite of what's wanted). Order, widest-required to narrowest: date (hides first) → pomodoro → weather → CPU/RAM/battery (hides last, right before things would start actually running out of room). The clock in `status-left` has no such floor since it's meant to survive at basically any width.

Two gotchas worth knowing if touching this again:
- **Don't have two `run -b` plugin scripts both rewrite `status-right`.** Both pomodoro-plus and tmux-weather work by reading `status-right`, string-replacing their own placeholder token, and writing it back — a classic read-modify-write. Since `-b` backgrounds them, two such scripts running concurrently race and one's edit can silently clobber the other's (confirmed: weather's `#{weather}` token was left completely unsubstituted, and toggling `@weather_on` only changed a stray space rather than the actual reading). Fix used here: weather's `#(...)` call is written directly into `status-right` in the conf itself instead of relying on its plugin script's own substitution, so only pomodoro still does the substitution dance (its `run -b` stays backgrounded since its setup script also needs to register keybindings, which deadlocks if run synchronously during config parse).
- Also patched a vendored plugin script directly (not just the conf): `tmux-weather/scripts/weather.sh` strips the space wttr.in always inserts after its weather icon (BSD `sed` on Mac doesn't support `\S`/`\s` — use `[^[:space:]]`/`[[:space:]]` instead).
- **`tmux-weather` swaps the sun icon for a moon at night.** wttr.in's one-line `%c` icon only varies by weather condition, never by time of day — a "Clear" reading shows ☀️ even at 2am. `weather.sh`'s `get_weather()` now requests `%m` (moon-phase icon, already correctly quantized by wttr.in — e.g. near-New shows 🌑, near-Full shows 🌕) and `%S`/`%s` (sunrise/sunset, same request, no extra network round trip) alongside the normal format, and swaps `☀️` for the moon icon when the current local time falls outside sunrise–sunset. Only the plain sun icon gets swapped — cloud/rain/snow icons etc. are already time-agnostic and untouched. No location is hardcoded; it rides on the same IP-based geolocation wttr.in already uses for the rest of the reading, so sunrise/sunset stay correct if the location ever changes.

## Starship config

Config: `starship/.config/starship/starship.toml` (pure preset style).

The config path is `~/.config/starship/starship.toml` (in a subdirectory, not the default `~/.config/starship.toml`), so `STARSHIP_CONFIG` must be exported. This is set in:
- `zsh/.zshrc` (for Mac and Arch)
- `lxplus/.bashrc.local` (for lxplus — starship isn't in PATH during the aliases glob loop, so lxplus handles it separately)

`scan_timeout = 100` is set at the top level to handle slow AFS filesystems on lxplus (default 30ms is too short).

Python module has `detect_extensions = []` and `detect_files = []` to skip scanning for Python files (avoids unnecessary delays on AFS).

`[os.symbols]` uses specific Nerd Font logo glyphs (from starship's own official `nerd-font-symbols` preset, not the stock emoji `[os]` shows by default): `Macos` (U+F302, Apple), `Arch` (U+F303, Arch Linux), and the Red Hat brand glyph (U+F111B) mapped to **four** keys — `RedHatEnterprise`, `Redhat`, `AlmaLinux`, `Fedora` — not just one. This shotgun approach exists because a first attempt mapping only `AlmaLinux` (going on this doc's own now-corrected claim that lxplus runs AlmaLinux) silently missed entirely: lxplus is real RHEL, confirmed via its own login MOTD, so starship's OS detection actually resolves the `RedHatEnterprise` key there, and the unmatched `AlmaLinux`-only config fell all the way back to starship's stock default (🎩, a plain top-hat emoji) with no warning. Since starship's OS-detection library doesn't expose which exact key a given RHEL-family box resolves to without testing it directly, and multiple stock defaults map to that same 🎩 emoji (`Redhat`, `RedHatEnterprise`, `Fedora`, `Nobara`), the fix maps every plausible one to the same glyph rather than risk a repeat silent miss on some other node. Rendering correctly depends on the *connecting* terminal having a Nerd Font configured, not on lxplus itself or specifically on kitty — since lxplus only selects which glyph to send, the terminal you're viewing it through does the actual rendering. Kitty already has JetBrainsMono/FiraCode Nerd Font installed on both Mac and Arch, and this icon block is long-standing/widely supported across Nerd Font builds, not a new addition — so it renders correctly connecting from kitty, but would show as a missing-glyph box from a terminal without a Nerd Font configured.

`scan_timeout`/the `[python]` block above aren't just documentation — a live lxplus login actually hit the `scan_timeout` warning this doc describes, meaning those settings had gone missing from the actual config at some point (likely during the jetpack/pure preset split) without this doc being caught up to date, or the settings restored. Both are back in the file now.

## Emacs config

Config: `emacs/.emacs.d/init.el`.

**Stows to `~/.emacs.d/init.el`, not the newer XDG `~/.config/emacs/init.el`.** Emacs 27+ only checks the XDG path if `~/.emacs.d` doesn't already exist — and it gets auto-created (holding just `auto-save-list/`) the moment Emacs runs even once with no init file, e.g. just checking `emacs --version`. Targeting the traditional `~/.emacs.d` path sidesteps that footgun entirely rather than depending on `~/.emacs.d` never having been touched.

Bootstrap is `package.el` + MELPA (`melpa.org/packages/`), refreshed on first run if `package-archive-contents` is empty — same shape as neovim's lazy.nvim bootstrap (auto-clone-if-missing), just via Emacs's built-in package manager instead of a third-party one.

Packages: `evil` + `evil-collection`, evil-mode on globally. `evil-want-integration`/`evil-want-keybinding` (the latter `nil`) **must be set before `evil` is loaded at all** — including transitively, e.g. during `package-install` of `evil-collection` itself, which can pull in `evil`'s autoloads before the rest of init.el runs. Confirmed empirically: setting these two lines anywhere after the `package-install` dolist (even before the explicit `(require 'evil)`) still throws evil-collection's "`evil-want-keybinding` was set to nil but not before loading evil" warning; the fix is putting both `setq` lines as the very first thing in the file, before `(require 'package)` even runs.

**C-v is deliberately left vim-native (visual-block select), not mirrored to neovim's `<C-v>` → paste remap.** The whole reason `kitty/pass_ctrl_v.py` exists (see kitty package above) is to let a bare `C-v` keystroke actually reach Emacs instead of being swallowed as a paste shortcut one layer up, in kitty — remapping C-v to paste again here, one layer down inside Emacs, would silently recreate the exact same problem. Paste stays on evil's own `p`/`P`.

**Deliberately minimal — do not re-add "sane defaults."** A first draft of this file also disabled the menu bar, tool bar, scroll bar, and startup screen. That broke the one thing those provide: the startup screen's "Emacs Tutorial" link and Help menu, which is how the tutorial was being navigated to at the time. Reverted — the ask was specifically package bootstrap + evil, nothing else, and that's all this file does now.

`aliases_not_lxplus.sh` (not `aliases_common.sh` — deliberately excluded from lxplus, a shared multi-user node where an idle background daemon isn't worth adding by default) aliases `emacs` to `emacsclient -nw -a ""`: always the terminal UI, and `-a ""` lazily auto-starts an `emacs --daemon` on first call if none is running, so the (nontrivial — package-initialize + evil-collection-init) startup cost is paid once instead of on every launch. `EDITOR`/`VISUAL` are untouched (still `nvim`, set in `mac/.zshrc.local`) — this only affects what typing `emacs` directly launches.

**Evil-mode's Normal state actively conflicts with following the vanilla Emacs tutorial** (`C-h t`), not just on `C-v` — `evil-motion-state-map` also repoints `C-f`/`C-b` to page-scroll and `C-n`/`C-p` to paste-pop, all four of which the tutorial teaches as basic cursor movement early on. For working through the tutorial itself, use `emacs -nw -Q` (bypasses this init.el and the daemon both) rather than the daemon-backed `emacs` alias. Otherwise, `C-z` toggles the current buffer into/out of "Emacs state," which disables evil entirely for that buffer — the practical way to get vanilla behavior without leaving your normal session.

## lxplus .bashrc.local

Initialization order matters:
1. PATH (`~/.local/bin`)
2. EDITOR/VISUAL (nvim if available, vim fallback)
3. `STARSHIP_CONFIG` + starship init
4. zoxide init (must be last — hooks into cd)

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

**OS:** lxplus runs real Red Hat Enterprise Linux, not AlmaLinux — confirmed directly from a live login MOTD ("Welcome to lxplus945.cern.ch, Red Hat Enterprise Linux release 9.8 (Plow)"). This corrects an earlier wrong claim in this doc (previously said AlmaLinux/RHEL-compatible); starship's OS detection agrees, resolving to the `RedHatEnterprise` key, not `AlmaLinux` (see Starship config section). Not independently confirmed whether `lxplus8.cern.ch` is also true RHEL or actually AlmaLinux — the two aliases weren't assumed identical here without evidence either way.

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
| `smart-suspend` | Smart suspend helper |
| `waybar-sensors` | Sensor data for waybar module |

## Global gitignore

`git/.gitignore_global` (stowed to `~/.gitignore_global`, wired via `core.excludesFile`) hides `CLAUDE.md`, `.claude/`, `AGENTS.md`, and `.agents/` from `git status` in every repo on the machine. This keeps AI context files out of project histories without referencing them in any project's own `.gitignore`.

**CLAUDE.md changes in this repo still show up.** Gitignore only suppresses *untracked* files. Since `CLAUDE.md` is already committed here, git tracks it normally — edits appear in `git status` and go into commits as usual.

If you ever need to force-add a file that's covered by the global gitignore (e.g. to start tracking a new `CLAUDE.md` in some repo where you want it committed): `git add -f CLAUDE.md`.

## Key constraints

- Alias files must parse in both `bash -n` and the target shell. Zsh-only syntax must be behind `[ -n "$ZSH_VERSION" ]` guards.
- Regex captures must use `${BASH_REMATCH[N]:-${match[N]}}` for bash/zsh compatibility.
- No hardcoded `/Users/` or `/home/` paths — test suite enforces portability.
- Shell scripts use `#!/bin/bash` (not zsh).
- `install.sh` must work without `stow` (manual symlink fallback for lxplus/AFS).
- lxplus uses bash (not zsh) — machine-local config is `.bashrc.local` there.
- `STARSHIP_CONFIG` is set in `.zshrc` (Mac/Arch) and `.bashrc.local` (lxplus) — the config lives at `~/.config/starship/starship.toml`, not the default path.
- zoxide init must come after starship init in `.bashrc.local` / `.zshrc.local` (zoxide hooks into cd and must be last).
- **`cd` itself is zoxide-powered on all three machines**, not just `z`/`zi`. Right after `zoxide init` in each `.zshrc.local`/`.bashrc.local`: `cd() { z "$@"; }`. This isn't a reimplementation — zoxide's own generated `z()` function is just a one-line wrapper around its real logic (`__zoxide_z "$@"`), and that logic already does a literal `cd` first for any argument that resolves to a real path (checked via `builtin cd -q -- "$1"`), only falling back to frecency-based fuzzy matching when the argument isn't a valid path — so `cd` loses nothing plain `cd` could do (`cd`, `cd -`, `cd /literal/path` all still work identically) and gains the fuzzy jump as a bonus. `z`/`zi` still work too, calling the exact same underlying function — no divergent logic between the two names. Wrapped inside the same `command -v zoxide` guard as the init line, so a machine without zoxide installed just keeps the real builtin `cd`, no degraded/broken state.

## Nicky's preferences

- Warm, enthusiastic collaboration — lean into creative decisions like naming and theming
- Art lover: pop art (Basquiat, Haring, Warhol), impressionists (Van Gogh, Monet, Degas, Renoir), Picasso
- Physics background — CERN/CMS, heavy ion physics, lxplus SSH access
- Vim user on remote machines, neovim locally
- Machine names follow an emotional theme: love (Arch), Happy (Ubuntu)
- Prefers Ctrl+C/V for copy/paste everywhere
- Aesthetics matter — naming, theming, and fun stuff are not dismissible
- Use `Foo`/`Bar`/`Baz`-style metasyntactic placeholder names in made-up code examples — enjoys running across them
