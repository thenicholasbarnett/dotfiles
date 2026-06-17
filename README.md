# dotfiles

Shell configuration for lxplus (CERN/CMS) and macOS. Features animated bear and wild prompts, CMS-specific aliases, and a modular sourcing system that works across bash and zsh.

---

## Structure

```
dotfiles/
├── bash/
│   ├── bear_prompt.sh        # reactive bear PS1 with drifting colors
│   ├── wild_prompt.sh        # rotating cast of bears, cats, and faces
│   ├── prompt_utils.sh       # history, colors, shell options
│   ├── aliases_common.sh     # aliases that work everywhere
│   ├── aliases_lxplus.sh     # lxplus/CERN specific
│   └── aliases_mac.sh        # macOS specific
├── git/
│   └── gitconfig             # git aliases and defaults
└── install.sh                # symlinks everything into place
```

---

## Install

### lxplus (bash, AFS)

```bash
git clone git@github.com:thenicholasbarnett/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
source ~/.bashrc
```

### macOS (zsh)

```bash
git clone git@github.com:thenicholasbarnett/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

Then add the sourcing loop to `~/.zshrc`:

```zsh
for f in ~/.config/bash/*.sh; do
    [[ "$f" == *bear_prompt.sh ]] && continue
    [[ "$f" == *wild_prompt.sh ]] && continue
    [ -f "$f" ] && source "$f"
done
```

```bash
source ~/.zshrc
```

`install.sh` detects lxplus vs macOS and symlinks the right alias file. It creates `~/.config/bash/prompt_active.sh` pointing at `bear_prompt.sh` by default. Bear and wild prompt files are excluded from the auto-sourcing loop — only `prompt_active.sh` loads the active prompt.

### Updating

```bash
cd ~/dotfiles && git pull
```

No re-sourcing needed — the symlinks in `~/.config/bash/` point directly into the repo.

---

## Bear prompt

A reactive bear `ʕ•ᴥ•ʔ` flanks the current directory. Three things roll independently on a randomized interval:

**Face** — 21 variants, with classic/subtle/chill/sleepy/lovey weighted to appear more often:

```
ʕ•ᴥ•ʔ  ʕ·ᴥ·ʔ  ʕ°ᴥ°ʔ  ʕ-ᴥ-ʔ  ʕ♥ᴥ♥ʔ        ← weighted
ʕ◉ᴥ◉ʔ  ʕ⊙ᴥ⊙ʔ  ʕ≧ᴥ≦ʔ  ʕ^ᴥ^ʔ  ʕ￫ᴥ￩ʔ  ʕ˘ᴥ˘ʔ  ← occasional
ʕ¬ᴥ¬ʔ  ʕ×ᴥ×ʔ  ʕ✿ᴥ✿ʔ  ʕ☆ᴥ☆ʔ  ʕ≖ᴥ≖ʔ        ← rare
```

**Color** — body cycles through 28 brown/dark/polar shades (70% brown, 20% dark, 10% polar). Ears roll independently — 60% match the body, 40% go one shade darker for a two-tone effect.

**Directory color** — drifts slowly through 9 shades of green. Neighboring shades are much more likely than big jumps:
```
very dark forest → dark → medium dark → medium → teal-green → muted → soft → olive → light
```

**Position** — 75% chance face stays on its current side, 25% chance it flips.

**On failure**, the bear stands alone with no directory: `ʕ×ᴥ×ʔ $`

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

A rotating cast of 35 faces — bears, cats, and ASCII expressions. Three rolls fire independently each interval, same timing distribution as bear mode:

**Face** — bears, cats, and ASCII faces:
```
ʕ•ᴥ•ʔ  ʕ◉ᴥ◉ʔ  ʕ-ᴥ-ʔ  ʕ°ᴥ°ʔ       ← bears
=(^.^)=  =(^ω^)=  =(^-^)=            ← cats
(•‿•)  (¬‿¬)  (≧▽≦)  ( ͡° ͜ʖ ͡°)    ← ASCII faces
```

**Color** — 20 schemes, split between single warm tones and harmonious multicolor combos (outer/inner/outer). Colors chosen for readability: coral, peach, honey gold, soft lavender, sky blue, soft mint, warm yellow — no harsh neons.

**Directory color** — steps forward 1–2 stops each interval around a 12-stop readable color wheel:
```
honey gold → peach → coral → pink → lavender → sky → teal → mint → olive → green → amber → golden → …
```

**Position** — 75% face right of directory, 25% face left.

**On failure**: `(×_×) $` alone in red.

---

## Switching prompts

```bash
bearmode    # switch to bear prompt
wildmode    # switch to wild prompt
```

Both swap `~/.config/bash/prompt_active.sh` and reload instantly — no sourcing needed.

---

## Aliases

### Common (lxplus + mac)
| Alias | Does |
|---|---|
| `ll` | `ls -lah` |
| `..` / `...` | go up 1 / 2 directories |
| `gs` / `gp` / `gl` | git status / push / log graph |
| `head20` / `tail20` | first / last 20 lines |
| `reload` | `source ~/.bashrc` |
| `bearmode` / `wildmode` | switch prompts |

### lxplus only
| Alias / Command | Does |
|---|---|
| `lxp813` or `lxplus813` | `ssh lxplus813` |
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

---

## Adding new modules

```bash
# Create the file
vim ~/dotfiles/bash/my_module.sh

# Symlink it
ln -sf ~/dotfiles/bash/my_module.sh ~/.config/bash/my_module.sh

# Reload
source ~/.bashrc   # or source ~/.zshrc on mac
```

The auto-sourcing loop picks it up automatically on next login.
