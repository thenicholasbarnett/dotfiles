# dotfiles

Shell configuration for lxplus (CERN/CMS) and macOS. Features animated bear, wild, and professional prompts, CMS-specific aliases, and a modular sourcing system that works across bash and zsh.

---

## Structure

The repo is organized as stow packages — each top-level folder mirrors your home directory. If stow is available, `install.sh` uses it. Otherwise it falls back to manual symlinks, so no extra dependencies are needed on systems like lxplus.

```
dotfiles/
├── bash/
│   └── .config/
│       └── bash/
│           ├── prompts/
│           │   ├── bear_prompt.sh        # reactive bear PS1
│           │   ├── wild_prompt.sh        # rotating cast of 90 faces
│           │   ├── prof_prompt.sh        # clean transient prompt
│           │   ├── prompt_utils.sh       # history, colors, shell options
│           │   └── prompt_active.sh      # default prompt (lamemode), switch with bmode/rmode/etc.
│           └── aliases/
│               ├── aliases_common.sh     # aliases that work everywhere
│               ├── aliases_lxplus.sh     # lxplus/CERN specific
│               └── aliases_mac.sh        # macOS specific
├── git/
│   └── .gitconfig                        # git aliases and defaults
├── install.sh                            # stow or manual symlinks
└── README.md
```

The shell rc file sources `aliases/` and `prompts/` separately, skipping the individual prompt files so only `prompt_active.sh` (the default) sets the PS1:

```zsh
# Source aliases
for f in ~/.config/bash/aliases/*.sh; do
    [ -f "$f" ] && source "$f"
done

# Source prompt utilities and active prompt
for f in ~/.config/bash/prompts/*.sh; do
    [[ "$f" == *bear_prompt.sh ]] && continue
    [[ "$f" == *wild_prompt.sh ]] && continue
    [[ "$f" == *prof_prompt.sh ]] && continue
    [ -f "$f" ] && source "$f"
done
```

---

## Install

```bash
git clone https://github.com/thenicholasbarnett/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install.sh
source ~/.bashrc   # or source ~/.zshrc on mac
```

If `stow` is installed (macOS: `brew install stow`), `install.sh` uses it. Otherwise it creates the symlinks directly — no extra dependencies needed. The default prompt is lamemode (plain `user@host dir %`). Use `rmode` to randomly pick a fancy prompt, or `bmode`/`wmode`/`pmode` to choose one directly.

Platform-specific alias files (`aliases_mac.sh`, `aliases_lxplus.sh`) have guards that bail out early on the wrong platform, so all files can be symlinked everywhere safely.

The sourcing loop skips `bear_prompt.sh` and `wild_prompt.sh` directly — only `prompt_active.sh` loads the active prompt, so both files can coexist without clobbering each other.

### Updating

```bash
cd ~/.dotfiles && git pull
```

No re-stowing needed — the symlinks already point into the repo.

### Adding a new stow package

To track a new config (e.g. vim):

```bash
mkdir -p ~/.dotfiles/vim/.config/nvim
mv ~/.config/nvim/init.lua ~/.dotfiles/vim/.config/nvim/
cd ~/.dotfiles && ./install.sh
git add vim && git commit -m "add vim config"
```

---

## Switching prompts

New shells start in lamemode (plain `user@host dir %`). Switch anytime:

```bash
bmode       # bear prompt
wmode       # wild prompt
pmode       # professional prompt
rmode       # randomly pick bear, wild, or prof
lmode       # back to plain default, unset all state
```

Each command sources the prompt directly and takes effect instantly. `lmode` also cleans up all state variables, useful if something goes wrong or you just need a clean terminal fast.

---

## Bear prompt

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

---

## Wild prompt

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

---

## Prof prompt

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

---

## Aliases

### Common (lxplus + mac)
| Alias | Does |
|---|---|
| `ll` | `ls -lah` |
| `..` / `...` | go up 1 / 2 directories |
| `gs` / `gp` / `gl` | git status / push / log graph |
| `gd` / `ga` / `gc` | git diff / add / commit -m |
| `head20` / `tail20` | first / last 20 lines |
| `logcheck` | `tail -n 50` — great for condor logs |
| `reload` | `source ~/.bashrc` |
| `bmode` / `wmode` / `pmode` | switch to bear / wild / prof prompt |
| `rmode` | random prompt |
| `lmode` | restore plain default prompt |

### lxplus only
| Alias / Command | Does |
|---|---|
| `lxp813` or `lxplus813` | `ssh lxplus813` (any node number) |
| `lxp?` | print current node name |
| `cms` | source CMS environment |
| `voms` | `voms-proxy-init --voms cms` |
| `crab` | source CRAB3 |
| `myeos` | `cd` to personal EOS directory |
| `condorq` / `condorstat` | HTCondor queue / status |

### macOS only
| Alias / Command | Does |
|---|---|
| `lxp813` or `lxplus813` | `ssh nbarnett@lxplus813.cern.ch` |
| `code` | open in VS Code |
| `brewup` | update + upgrade + cleanup Homebrew |
| `showfiles` / `hidefiles` | toggle hidden files in Finder |
| `pbc` / `pbp` | copy / paste via clipboard |

---

## Adding new modules

```bash
# Create the file
vim ~/.dotfiles/bash/my_module.sh

# Symlink it
ln -sf ~/.dotfiles/bash/my_module.sh ~/.config/bash/my_module.sh

# Reload
source ~/.bashrc   # or source ~/.zshrc on mac
```

The auto-sourcing loop picks it up automatically on next login.
