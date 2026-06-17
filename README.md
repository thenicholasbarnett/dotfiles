# dotfiles

Shell configuration for lxplus (CERN/CMS) and macOS.

## Structure

```
dotfiles/
├── bash/
│   ├── bear_prompt.sh        # reactive random bear PS1
│   ├── prompt_utils.sh       # history, colors, shell options
│   ├── aliases_common.sh     # aliases that work everywhere
│   ├── aliases_lxplus.sh     # lxplus/CERN specific
│   └── aliases_mac.sh        # macOS specific
├── git/
│   └── gitconfig             # git aliases and defaults
└── install.sh                # symlinks everything into place
```

## Install

```bash
git clone https://github.com/thenicholasbarnett/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
source ~/.bashrc
```

`install.sh` detects whether you're on lxplus or macOS and symlinks the right alias file automatically. It also patches `~/.bashrc` to source everything in `~/.config/bash/` — so adding new modules in the future is just a matter of dropping a new `.sh` file in `bash/` and re-running `install.sh`.

## Bear prompt

The PS1 features a reactive bear `ʕ•ᴥ•ʔ` that:
- Shows a sad bear `ʕ×ᴥ×ʔ` on failed commands
- Randomly cycles through personality variants every 10 successful commands
- Failed commands don't count toward the cycle

Variants: `ʕ•ᴥ•ʔ` `ʕ◉ᴥ◉ʔ` `ʕ-ᴥ-ʔ` `ʕ°ᴥ°ʔ` `ʕ⊙ᴥ⊙ʔ` `ʕ≧ᴥ≦ʔ`

## Adding new modules

```bash
# Create a new module
vim ~/dotfiles/bash/my_new_module.sh

# Symlink it
ln -sf ~/dotfiles/bash/my_new_module.sh ~/.config/bash/my_new_module.sh

# Reload
source ~/.bashrc
```
