# dotfiles

Shell, editor, and configuration for lxplus (CERN/CMS), macOS, and Arch Linux. Features animated bear, wild, and professional prompts, CMS-specific aliases, vim config, and a modular sourcing system that works across bash and zsh.

---

## Structure

The repo is organized as stow packages — each top-level folder mirrors your home directory. Complete `.bashrc` and `.zshrc` files live in the repo and get symlinked into place, so the shell config is fully version-controlled with nothing to manually maintain.

```
dotfiles/
├── bash/
│   ├── .bashrc                           # complete bashrc (sources shell config)
│   └── .inputrc                          # readline config (no bell, all platforms)
├── zsh/
│   └── .zshrc                            # complete zshrc (sources shell config)
├── shell/
│   └── .config/
│       └── shell/
│           ├── prompts/
│           │   ├── bear_prompt.sh        # reactive bear PS1
│           │   ├── wild_prompt.sh        # rotating cast of 90 faces
│           │   ├── prof_prompt.sh        # clean transient prompt
│           │   ├── starship_prompt.sh   # starship cross-shell prompt
│           │   ├── prompt_utils.sh       # history, colors, shell options
│           │   └── prompt_active.sh      # default prompt (lamemode)
│           └── aliases/
│               ├── aliases_arch.sh       # Arch Linux specific
│               ├── aliases_common.sh     # aliases that work everywhere
│               ├── aliases_lxplus.sh     # lxplus/CERN specific
│               ├── aliases_mac.sh        # macOS specific
│               └── aliases_not_lxplus.sh # SSH to lxplus (all personal machines)
├── git/
│   └── .gitconfig                        # git aliases and defaults
├── vim/
│   └── .vimrc                            # vim settings
├── tmux/
│   └── .tmux.conf                        # tmux config (Ctrl+Space prefix)
├── install.sh                            # stow or manual symlinks
└── test.sh                               # validate structure, syntax, aliases
```

Both `.bashrc` and `.zshrc` source the same alias and prompt files from the `shell` package (`~/.config/shell/`). The sourcing loop skips the individual prompt files so only `prompt_active.sh` (lamemode) loads at startup — the fancy prompts are activated on demand via `prompt bear`, `prompt wild`, `prompt prof`, `prompt starship`, or `prompt random`:

```bash
# Source aliases
for f in ~/.config/shell/aliases/*.sh; do
    [ -f "$f" ] && source "$f"
done

# Source prompt utilities and active prompt
for f in ~/.config/shell/prompts/*.sh; do
    [[ "$f" == *bear_prompt.sh ]] && continue
    [[ "$f" == *wild_prompt.sh ]] && continue
    [[ "$f" == *prof_prompt.sh ]] && continue
    [[ "$f" == *starship_prompt.sh ]] && continue
    [ -f "$f" ] && source "$f"
done
```

The `.bashrc` also sources `/etc/bashrc` for system defaults (needed on lxplus/CentOS).

---

## Install

```bash
git clone https://github.com/thenicholasbarnett/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install.sh
source ~/.bashrc   # or source ~/.zshrc on mac
```

If `stow` is installed (macOS: `brew install stow`), `install.sh` uses it. Otherwise it falls back to manual symlinks — no extra dependencies needed. This matters on systems like lxplus where stow isn't available.

If any target files (`.bashrc`, `.zshrc`, `.vimrc`, `.tmux.conf`, `.gitconfig`) already exist as regular files, `install.sh` backs them up to `<file>.bak` before creating the symlinks. Existing symlinks are replaced in place.

`install.sh` handles all packages:

| Package | Symlinks |
|---|---|
| `bash` | `~/.bashrc`, `~/.inputrc` |
| `zsh` | `~/.zshrc` |
| `shell` | `~/.config/shell/{prompts,aliases}/` |
| `git` | `~/.gitconfig` |
| `vim` | `~/.vimrc` |
| `tmux` | `~/.tmux.conf` |
| `reference-txt` | `~/reference-txt/{shell,vim,tmux}-reference.txt` |

Platform-specific alias files have guards that bail out early on the wrong platform, so all files can be symlinked everywhere safely. `aliases_not_lxplus.sh` loads on any non-lxplus machine (SSH to lxplus), while `aliases_mac.sh`, `aliases_arch.sh`, and `aliases_lxplus.sh` are platform-specific.

### Updating

```bash
cd ~/.dotfiles && git pull
```

No re-stowing needed — the symlinks already point into the repo.

### Adding a new stow package

To track a new config (e.g. alacritty):

```bash
mkdir -p ~/.dotfiles/alacritty/.config/alacritty
mv ~/.config/alacritty/alacritty.toml ~/.dotfiles/alacritty/.config/alacritty/
cd ~/.dotfiles && ./install.sh
git add alacritty && git commit -m "add alacritty config"
```

For configs that live directly in `$HOME` (like `.vimrc`), the file goes at the package root:

```bash
mkdir -p ~/.dotfiles/vim
mv ~/.vimrc ~/.dotfiles/vim/.vimrc
```

---

## No bells

Terminal bells are disabled everywhere. Zsh has `unsetopt BEEP` in `.zshrc`, and `~/.inputrc` sets `bell-style none` for all readline apps (bash, python REPL, node, psql, gdb, etc.). No more beeping on tab completion.

---

## Switching prompts

New shells start in lamemode (the system default prompt). Switch anytime:

```bash
prompt bear       # or: prompt b
prompt wild       # or: prompt w
prompt prof       # or: prompt p
prompt starship   # or: prompt s — cross-shell starship prompt (requires starship)
prompt random     # or: prompt r — randomly pick bear, wild, prof, or starship
prompt lame       # or: prompt l — back to plain default, unset all state
```

Each command sources the prompt directly and takes effect instantly — no confirmation message, just the new prompt. `prompt lame` unsets PS1 to restore the system default prompt and cleans up all state variables, useful if something goes wrong or you just need a clean terminal fast.

---

<details>
<summary><h2>Bear prompt</h2></summary>

A reactive bear flanks (or splits) the current directory name. Four things roll independently on a randomized interval:

**Face** — 21 variants, with the most normal ones weighted to appear more often:

```
ʕ•ᴥ•ʔ  ʕ·ᴥ·ʔ  ʕ°ᴥ°ʔ  ʕ-ᴥ-ʔ  ʕ♥ᴥ♥ʔ        ← weighted
ʕ◉ᴥ◉ʔ  ʕ⊙ᴥ⊙ʔ  ʕ≧ᴥ≦ʔ  ʕ^ᴥ^ʔ  ʕ￫ᴥ￩ʔ  ʕ˘ᴥ˘ʔ  ← occasional
ʕ¬ᴥ¬ʔ  ʕ×ᴥ×ʔ  ʕ✿ᴥ✿ʔ  ʕ☆ᴥ☆ʔ  ʕ≖ᴥ≖ʔ        ← rare
```

**Body color** — 28 shades, heavily skewed toward browns (70% brown, 20% dark, 10% polar white). Ears roll independently — 60% match the body, 40% go one shade darker for a two-tone effect.

**Directory color** — drifts slowly through 9 shades of green. Neighboring shades are much more likely than big jumps:
```
very dark forest → dark → medium dark → medium → teal-green → muted → soft → olive → light
```

**Position** — sticky with a preference for the right side. Each interval rolls independently:

| Current position | → right | → left | → middle |
|---|---|---|---|
| right | 63% | 27% | 10% |
| left | 73% | 17% | 10% |
| middle | 73% | 17% | 10% |

When in the middle, the face splits the directory name with a space on each side. The split point follows a Gaussian distribution centered on the middle letter — so `dot ʕ•ᴥ•ʔ files` is common, `d ʕ•ᴥ•ʔ otfiles` is rare:

```
dotfiles ʕ•ᴥ•ʔ $          ← right (most common)
ʕ·ᴥ·ʔ dotfiles $          ← left
dot ʕ♥ᴥ♥ʔ files $         ← middle (Gaussian split)
d ʕ≖ᴥ≖ʔ otfiles $         ← middle edge (rare)
```

**Eye color** — rolls independently each interval. 40% of the time eyes match the body color. Otherwise one of:

| Color | Probability |
|---|---|
| Brown | 15% |
| Blue | 10% |
| Green, Hazel, Grey, Amber, Red, Violet, Gold | 5% each |

**On failure** the bear stands alone with no directory: `ʕ×ᴥ×ʔ $`

**Interval** — randomized with an exponential decay tail:

| Probability | Interval |
|---|---|
| 60% | 3–7 commands |
| 20% | 8–10 commands |
| 13% | 11–15 commands |
| 5% | 16–25 commands |
| 2% | 26–40 commands |

</details>

---

<details>
<summary><h2>Wild prompt</h2></summary>

A rotating cast of **90 faces** across five tiers. Four things roll independently each interval, same timing distribution as bear mode:

**Face pool** — weighted toward friendly normals:

| Tier | Slots | Examples |
|---|---|---|
| Bears (classics weighted) | 16 | `ʕ•ᴥ•ʔ` `ʕ♥ᴥ♥ʔ` `ʕ☆ᴥ☆ʔ` `ʕ≖ᴥ≖ʔ` |
| Cats (classics weighted) | 14 | `=(^.^)=` `=(≧ω≦)=` `=(^人^)=` |
| Normal happy (double-weighted) | 24 | `(•‿•)` `(◕‿◕)` `(˘▽˘)` `(｡♥‿♥｡)` |
| Expressive / fun | 26 | `(づ｡◕‿‿◕｡)づ` `(눈_눈)` `(⊙ω⊙)` `(T▽T)` |
| Silly / rare | 10 | `ᕙ(⇀‸↼‶)ᕗ` `┌(・。・)┘` `(∩｀-´)⊃━☆ﾟ.*` |

**Face color** — 20 schemes, 10 solid warm tones and 10 harmonious multicolor combos (outer/inner/outer). Colors chosen for readability: coral, peach, honey gold, soft lavender, sky blue, soft mint — no harsh neons.

**Directory color** — steps forward 1–2 stops each interval around a 12-stop readable color wheel:
```
honey gold → peach → coral → pink → lavender → sky → teal → mint → olive → green → amber → golden → …
```

**Position** — same sticky logic as bear mode (10% middle with Gaussian split).

**Eye color** — same distribution as bear mode, tints the inner characters of each face independently of the face color scheme.

**On failure**: `(×_×) $` alone in red.

</details>

---

<details>
<summary><h2>Prof prompt</h2></summary>

A clean, minimal prompt. The current directory path appears in blue above a bold pink `>`. In zsh, the prompt is transient — previous prompts in scrollback collapse to just `>`, keeping the terminal clean:

```
~/projects/myapp
> ls
file1  file2

~/projects/myapp
> cd ..

~/projects
>
```

Only the current prompt shows the directory path. Previous paths disappear from scrollback as you work.

</details>

---

## Vim

Minimal `.vimrc` with quality-of-life defaults:

| Setting | What it does |
|---|---|
| `number` | Shows line numbers |
| `clipboard=unnamedplus` | System clipboard for yank/paste |
| `syntax on` | Syntax highlighting |

A portable vim reference sheet is included — run `help vim` to see movement, editing, text objects, search/replace, windows, marks, and registers.

---

## Tmux

Portable tmux config with no plugins or external dependencies — works on any tmux 2.4+ including lxplus8 (tmux 2.7).

| Setting | What it does |
|---|---|
| `Ctrl+Space` prefix | Replaces the default `Ctrl+b` |
| `\|` / `-` | Split panes horizontal / vertical (in current path) |
| `h` / `j` / `k` / `l` | Navigate panes (vim-style) |
| `H` / `J` / `K` / `L` | Resize panes |
| Vi copy mode | `Enter` → copy mode, `v` → select, `y` → yank |
| Mouse | Click panes, drag to resize, scroll |
| `screen-256color` | Universal terminal type (lxplus compatible) |
| 50k scrollback | Default is 2k |
| 10ms escape delay | Default 500ms makes vim sluggish |
| Windows from 1 | No more reaching for 0 |
| `r` | Reload config |

Run `help tmux` to see the full reference sheet covering sessions, windows, panes, copy mode, and navigation.

---

## Aliases

### Common (everywhere)
| Alias | Does |
|---|---|
| `ll` | `ls -lah` |
| `..` / `...` / `....` | go up 1 / 2 / 3 directories |
| `gs` / `gp` / `gl` | git status / push / log graph |
| `gb` / `gd` / `ga` / `gc` | git branch / diff / add / commit -m |
| `tt name` | attach or create tmux session |
| `td name` | kill tmux session |
| `ts` | list tmux sessions |
| `t50 file` / `h20 file` | tail/head with any number (e.g. `t100 log.txt`) |
| `prompt bear` / `wild` / `prof` / `starship` | switch prompt mode |
| `prompt random` | random prompt |
| `prompt lame` | restore plain default prompt |

### lxplus only
| Alias / Command | Does |
|---|---|
| `lxp813` or `lxplus813` | `ssh lxplus813` (any node number) |
| `lxq` | print current node name |
| `cms` | source CMS environment |
| `voms` | `voms-proxy-init --voms cms` |
| `scrab` | source CRAB3 |
| `work` | `cd` to AFS work directory |
| `group` | `cd` to EOS group directory |
| `condorq` / `condorstat` | HTCondor queue / status |

### Not lxplus (all personal machines)
| Alias / Command | Does |
|---|---|
| `lxp` / `lxplus` | `ssh nbarnett@lxplus.cern.ch` |
| `lxp813` or `lxplus813` | `ssh nbarnett@lxplus813.cern.ch` |

### macOS only
| Alias / Command | Does |
|---|---|
| `code` | open in VS Code |
| `brewup` | update + upgrade + cleanup Homebrew |
| `showfiles` / `hidefiles` | toggle hidden files in Finder |
| `pbc` / `pbp` | copy / paste via clipboard |

---

## Git config

Managed via `git/.gitconfig`. Includes:

| Alias | Expands to |
|---|---|
| `git st` | `git status` |
| `git co` | `git checkout` |
| `git br` | `git branch` |
| `git lg` | `git log --oneline --graph --decorate` |
| `git undo` | `git reset HEAD~1 --mixed` |
| `git unstage` | `git reset HEAD --` |

Defaults: vim as editor, `autocrlf = input`, `push.default = simple`, `pull.rebase = false`, default branch `main`.

---

## Testing

Run the test suite to validate everything:

```bash
./test.sh
```

This checks:
- All expected files exist and are executable where needed
- Shell syntax is valid (`bash -n` / `zsh -n`)
- All aliases and functions are defined in the right files
- Bear and wild prompt face pools match their declared pool sizes
- Git, vim, and tmux configs have required sections
- Stow package structure is correct (bash, shell, zsh, git, vim, tmux)
- Install script references all packages
- No hardcoded `/Users/` or `/home/` paths (portability)
