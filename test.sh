#!/usr/bin/env bash
# test.sh — validate dotfiles structure, syntax, and install behavior
set -euo pipefail

DOTFILES="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PASS=0
FAIL=0

pass() { PASS=$((PASS + 1)); printf "  \e[32m✓\e[0m %s\n" "$1"; }
fail() { FAIL=$((FAIL + 1)); printf "  \e[31m✗\e[0m %s\n" "$1"; }
check() { if eval "$1"; then pass "$2"; else fail "$2"; fi; }
section() { printf "\n\e[1m%s\e[0m\n" "$1"; }

# ── File structure ──────────────────────────────────────────────────────────
section "File structure"

EXPECTED_FILES=(
    install.sh
    bash/.bashrc
    aliases/.config/shell/aliases/aliases_arch.sh
    aliases/.config/shell/aliases/aliases_common.sh
    aliases/.config/shell/aliases/aliases_lxplus.sh
    aliases/.config/shell/aliases/aliases_mac.sh
    aliases/.config/shell/aliases/aliases_not_lxplus.sh
    zsh/.zshrc
    git/.config/git/config
    vim/.vimrc
)
for f in "${EXPECTED_FILES[@]}"; do
    check "[ -f '$DOTFILES/$f' ]" "$f exists"
done

check "[ -x '$DOTFILES/install.sh' ]" "install.sh is executable"
check "grep -q 'set -o vi' '$DOTFILES/bash/.bashrc'" "bash/.bashrc enables vi-mode standard everywhere"

# ── Shell syntax ────────────────────────────────────────────────────────────
section "Shell syntax (bash -n)"

SHELL_FILES=(
    install.sh
    bash/.bashrc
    aliases/.config/shell/aliases/aliases_arch.sh
    aliases/.config/shell/aliases/aliases_lxplus.sh
    aliases/.config/shell/aliases/aliases_mac.sh
    aliases/.config/shell/aliases/aliases_not_lxplus.sh
)
for f in "${SHELL_FILES[@]}"; do
    check "bash -n '$DOTFILES/$f' 2>/dev/null" "$f parses cleanly"
done
ZSH_ONLY_FILES=(
    aliases/.config/shell/aliases/aliases_common.sh
    zsh/.zshrc
)
for f in "${ZSH_ONLY_FILES[@]}"; do
    check "zsh -n '$DOTFILES/$f' 2>/dev/null" "$f parses cleanly (zsh — has zsh-only syntax)"
done

# ── Alias definitions ──────────────────────────────────────────────────────
section "Alias definitions"

COMMON_ALIASES=(ll la gs gp gl gb gd ga gc td ts lxp lxplus path)
for a in "${COMMON_ALIASES[@]}"; do
    check "grep -q \"alias ${a}=\" '$DOTFILES/aliases/.config/shell/aliases/aliases_common.sh'" \
        "common alias '$a' defined"
done

check "grep -qE '^tt\\(\\)' '$DOTFILES/aliases/.config/shell/aliases/aliases_common.sh'" \
    "common alias 'tt' defined as function"

MAC_ALIASES=(code showfiles hidefiles pbp pbc brewup)
for a in "${MAC_ALIASES[@]}"; do
    check "grep -q \"alias ${a}=\\|alias '${a}'=\" '$DOTFILES/aliases/.config/shell/aliases/aliases_mac.sh'" \
        "mac alias '$a' defined"
done

LXPLUS_ALIASES=(scrab voms cq cs)
for a in "${LXPLUS_ALIASES[@]}"; do
    check "grep -qE \"alias ['\\\"]?${a}['\\\"]?=\" '$DOTFILES/aliases/.config/shell/aliases/aliases_lxplus.sh'" \
        "lxplus alias '$a' defined"
done

NOT_LXPLUS_ALIASES=(emacs)
for a in "${NOT_LXPLUS_ALIASES[@]}"; do
    check "grep -qE \"alias ['\\\"]?${a}['\\\"]?=\" '$DOTFILES/aliases/.config/shell/aliases/aliases_not_lxplus.sh'" \
        "not-lxplus alias '$a' defined"
done
check "! grep -q 'alias emacs=' '$DOTFILES/aliases/.config/shell/aliases/aliases_common.sh'" \
    "emacs alias is not in aliases_common.sh (lxplus should not get it)"

# ── Platform guards ───────────────────────────────────────────────────────
section "Platform guards"

check "head -5 '$DOTFILES/aliases/.config/shell/aliases/aliases_arch.sh' | grep -q 'return'" \
    "arch aliases have platform guard"
check "head -5 '$DOTFILES/aliases/.config/shell/aliases/aliases_lxplus.sh' | grep -q 'return'" \
    "lxplus aliases have platform guard"
check "head -5 '$DOTFILES/aliases/.config/shell/aliases/aliases_mac.sh' | grep -q 'return'" \
    "mac aliases have platform guard"
check "head -5 '$DOTFILES/aliases/.config/shell/aliases/aliases_not_lxplus.sh' | grep -q 'return'" \
    "not-lxplus aliases have platform guard"

# ── Function definitions ───────────────────────────────────────────────────
section "Function definitions"

COMMON_FUNCTIONS=(_ht_cmd _lxp_ssh)
for fn in "${COMMON_FUNCTIONS[@]}"; do
    check "grep -q '${fn}()' '$DOTFILES/aliases/.config/shell/aliases/aliases_common.sh'" \
        "function '$fn' in aliases_common.sh"
done

check "grep -q 'command_not_found_handle()' '$DOTFILES/aliases/.config/shell/aliases/aliases_not_lxplus.sh'" \
    "function 'command_not_found_handle' in aliases_not_lxplus.sh"
check "grep -q 'command_not_found_handler()' '$DOTFILES/aliases/.config/shell/aliases/aliases_not_lxplus.sh'" \
    "function 'command_not_found_handler' in aliases_not_lxplus.sh (zsh)"

LXPLUS_DIR_FUNCTIONS=(group work home)
for fn in "${LXPLUS_DIR_FUNCTIONS[@]}"; do
    check "grep -q '${fn}() {' '$DOTFILES/aliases/.config/shell/aliases/aliases_lxplus.sh'" \
        "function '$fn' in aliases_lxplus.sh"
done
check "grep -q '_dircmd_complete()' '$DOTFILES/aliases/.config/shell/aliases/aliases_lxplus.sh'" \
    "function '_dircmd_complete' in aliases_lxplus.sh"

# ── Git config ─────────────────────────────────────────────────────────────
section "Git config"

check "grep -q '^\[user\]' '$DOTFILES/git/.config/git/config'" "git config has [user] section"
check "grep -q 'name = ' '$DOTFILES/git/.config/git/config'" "git config has user.name"
check "grep -q 'email = ' '$DOTFILES/git/.config/git/config'" "git config has user.email"
check "grep -q '^\[core\]' '$DOTFILES/git/.config/git/config'" "git config has [core] section"
check "grep -q '^\[alias\]' '$DOTFILES/git/.config/git/config'" "git config has [alias] section"
check "grep -q 'defaultBranch = main' '$DOTFILES/git/.config/git/config'" "default branch is main"

# ── Vim config ─────────────────────────────────────────────────────────────
section "Vim config"

check "grep -q 'set number' '$DOTFILES/vim/.vimrc'" "vim has line numbers"

# ── Emacs config ───────────────────────────────────────────────────────────
section "Emacs config"

check "[ -f '$DOTFILES/emacs/.emacs.d/init.el' ]" "emacs has init.el"
check "grep -q 'evil-mode 1' '$DOTFILES/emacs/.emacs.d/init.el'" "emacs enables evil-mode"
check "grep -q 'evil-collection-init' '$DOTFILES/emacs/.emacs.d/init.el'" "emacs enables evil-collection"
check "grep -q 'evil-want-keybinding nil' '$DOTFILES/emacs/.emacs.d/init.el'" \
    "emacs sets evil-want-keybinding nil (required before evil loads)"

# ── Stow structure ─────────────────────────────────────────────────────────
section "Stow package structure"

check "[ -f '$DOTFILES/bash/.bashrc' ]" "bash package has .bashrc at root (stow-ready)"
check "[ -d '$DOTFILES/aliases' ]" "aliases package directory exists"
check "[ -d '$DOTFILES/aliases/.config/shell/aliases' ]" "aliases package has aliases/ (stow-ready)"
check "[ -d '$DOTFILES/zsh' ]" "zsh package directory exists"
check "[ -f '$DOTFILES/zsh/.zshrc' ]" "zsh package has .zshrc at root (stow-ready)"
check "[ -d '$DOTFILES/git' ]" "git package directory exists"
check "[ -f '$DOTFILES/git/.config/git/config' ]" "git package has config at XDG path (stow-ready)"
check "[ -d '$DOTFILES/vim' ]" "vim package directory exists"
check "[ -f '$DOTFILES/vim/.vimrc' ]" "vim package has .vimrc at root (stow-ready)"
check "[ -d '$DOTFILES/kitty' ]" "kitty package directory exists"
check "[ -f '$DOTFILES/kitty/.config/kitty/kitty.conf' ]" "kitty package has kitty.conf (stow-ready)"

# ── New shared packages ────────────────────────────────────────────────────
section "Shared packages (new)"

check "[ -d '$DOTFILES/neovim/.config/nvim' ]" "neovim package has .config/nvim/ (stow-ready)"
check "[ -f '$DOTFILES/neovim/.config/nvim/init.lua' ]" "neovim package has init.lua"
check "[ -d '$DOTFILES/starship/.config/starship' ]" "starship package has .config/starship/ (stow-ready)"
check "[ -f '$DOTFILES/starship/.config/starship/starship.toml' ]" "starship package has starship.toml"
check "[ -d '$DOTFILES/kitty/.local/bin' ]" "kitty package has .local/bin/ (stow-ready)"
check "[ -f '$DOTFILES/kitty/.local/bin/kitty-random' ]" "kitty package has kitty-random"
check "[ -x '$DOTFILES/kitty/.local/bin/kitty-random' ]" "kitty-random is executable"
check "[ -f '$DOTFILES/kitty/.config/kitty/pass_ctrl_v.py' ]" "kitty package has pass_ctrl_v.py"
check "[ -d '$DOTFILES/emacs/.emacs.d' ]" "emacs package has .emacs.d/ (stow-ready)"
check "[ -f '$DOTFILES/emacs/.emacs.d/init.el' ]" "emacs package has init.el"
check "[ -d '$DOTFILES/claude/.claude' ]" "claude package has .claude/ (stow-ready)"
check "[ -f '$DOTFILES/claude/.claude/statusline-command.sh' ]" "claude package has statusline-command.sh"
check "bash -n '$DOTFILES/claude/.claude/statusline-command.sh'" "statusline-command.sh has valid bash syntax"

# ── Arch-only packages ─────────────────────────────────────────────────────
section "Arch-only packages"

check "[ -d '$DOTFILES/arch/.config/hypr' ]" "arch has .config/hypr/"
check "[ -f '$DOTFILES/arch/.config/hypr/hyprland.lua' ]" "arch has hyprland.lua"
check "[ -f '$DOTFILES/arch/.config/hypr/hyprlock.conf' ]" "arch has hyprlock.conf"
check "[ -f '$DOTFILES/arch/.config/hypr/hypridle.conf' ]" "arch has hypridle.conf"

check "[ -d '$DOTFILES/arch/.config/waybar' ]" "arch has .config/waybar/"
check "[ -f '$DOTFILES/arch/.config/waybar/config.jsonc' ]" "arch has waybar config.jsonc"
check "[ -f '$DOTFILES/arch/.config/waybar/style.css' ]" "arch has waybar style.css"

check "[ -d '$DOTFILES/arch/.config/wofi' ]" "arch has .config/wofi/"
check "[ -f '$DOTFILES/arch/.config/wofi/config' ]" "arch has wofi config"
check "[ -f '$DOTFILES/arch/.config/wofi/style.css' ]" "arch has wofi style.css"

check "[ -d '$DOTFILES/arch/.config/mako' ]" "arch has .config/mako/"
check "[ -f '$DOTFILES/arch/.config/mako/config' ]" "arch has mako config"

check "[ -d '$DOTFILES/arch/.config/eww' ]" "arch has .config/eww/"
check "[ -f '$DOTFILES/arch/.config/eww/eww.yuck' ]" "arch has eww.yuck"
check "[ -f '$DOTFILES/arch/.config/eww/eww.scss' ]" "arch has eww.scss"

check "[ -d '$DOTFILES/arch/.local/bin' ]" "arch package has .local/bin/ (stow-ready)"

ARCH_SCRIPTS=(lock video-wallpaper wallpaper-audio-toggle mousepad-toggle spotify-toggle
              border-colors video-wallpaper-pick video-wallpaper-pick-eww power-menu
              wallpaper-pick wallpaper-thumbs smart-suspend waybar-sensors)
for s in "${ARCH_SCRIPTS[@]}"; do
    check "[ -f '$DOTFILES/arch/.local/bin/$s' ]" "arch has $s"
    check "[ -x '$DOTFILES/arch/.local/bin/$s' ]" "$s is executable"
done

# ── Lua syntax ─────────────────────────────────────────────────────────────
section "Lua syntax"

LUA_FILES=(
    neovim/.config/nvim/init.lua
    arch/.config/hypr/hyprland.lua
)
if command -v luac &>/dev/null; then
    for f in "${LUA_FILES[@]}"; do
        check "luac -p '$DOTFILES/$f' 2>/dev/null" "$f parses cleanly (luac)"
    done
else
    printf "  \e[33m-\e[0m luac not available, skipping Lua syntax checks\n"
fi

# ── Elisp syntax ───────────────────────────────────────────────────────────
section "Elisp syntax"

ELISP_PARSE='(with-temp-buffer (insert-file-contents (pop command-line-args-left)) (goto-char (point-min)) (condition-case nil (while t (read (current-buffer))) (end-of-file t)))'
if command -v emacs &>/dev/null; then
    check "emacs -Q --batch --eval \"$ELISP_PARSE\" '$DOTFILES/emacs/.emacs.d/init.el' 2>/dev/null" \
        "emacs/.emacs.d/init.el parses cleanly"
else
    printf "  \e[33m-\e[0m emacs not available, skipping Elisp syntax checks\n"
fi

# ── Shell script syntax (new scripts) ─────────────────────────────────────
section "Script syntax (new)"

check "bash -n '$DOTFILES/kitty/.local/bin/kitty-random' 2>/dev/null" "kitty-random parses cleanly"
for s in "${ARCH_SCRIPTS[@]}"; do
    check "bash -n '$DOTFILES/arch/.local/bin/$s' 2>/dev/null" "arch/$s parses cleanly"
done

# ── Python syntax (new scripts) ────────────────────────────────────────────
section "Python syntax (new)"

if command -v python3 &>/dev/null; then
    check "python3 -c \"compile(open('$DOTFILES/kitty/.config/kitty/pass_ctrl_v.py').read(), 'pass_ctrl_v.py', 'exec')\"" \
        "kitty/pass_ctrl_v.py parses cleanly"
else
    printf "  \e[33m-\e[0m python3 not available, skipping Python syntax checks\n"
fi

# ── Machine packages ──────────────────────────────────────────────────────
section "Machine packages"

MACHINE_PACKAGES=(arch mac lxplus)
for m in "${MACHINE_PACKAGES[@]}"; do
    check "[ -d '$DOTFILES/$m' ]" "$m/ package directory exists"
    if [ "$m" = "lxplus" ]; then
        check "[ -f '$DOTFILES/$m/.bashrc.local' ]" "$m/.bashrc.local exists"
    elif [ "$m" = "mac" ]; then
        check "[ -f '$DOTFILES/$m/.zshrc.local' ]" "$m/.zshrc.local exists"
        check "[ -f '$DOTFILES/$m/.bashrc.local' ]" "$m/.bashrc.local exists"
    else
        check "[ -f '$DOTFILES/$m/.zshrc.local' ]" "$m/.zshrc.local exists"
    fi
    check "[ -f '$DOTFILES/$m/install-tools.sh' ]" "$m/install-tools.sh exists"
    check "[ -x '$DOTFILES/$m/install-tools.sh' ]" "$m/install-tools.sh is executable"
    check "bash -n '$DOTFILES/$m/install-tools.sh' 2>/dev/null" "$m/install-tools.sh parses cleanly"
    check "[ -f '$DOTFILES/$m/.stow-local-ignore' ]" "$m/.stow-local-ignore exists (excludes install-tools.sh)"
    check "grep -q 'install-tools' '$DOTFILES/$m/.stow-local-ignore'" "$m/.stow-local-ignore excludes install-tools.sh"
done

# rc.local files — zsh syntax for arch/mac, bash syntax for lxplus
for m in arch mac; do
    check "zsh -n '$DOTFILES/$m/.zshrc.local' 2>/dev/null" "$m/.zshrc.local parses cleanly (zsh)"
done
check "bash -n '$DOTFILES/lxplus/.bashrc.local' 2>/dev/null" "lxplus/.bashrc.local parses cleanly (bash)"
check "bash -n '$DOTFILES/mac/.bashrc.local' 2>/dev/null" "mac/.bashrc.local parses cleanly (bash)"

# Machine-specific content checks
check "grep -q 'zoxide' '$DOTFILES/arch/.zshrc.local'" "arch zshrc.local sets up zoxide"
check "grep -q 'starship' '$DOTFILES/zsh/.zshrc'" "zshrc initializes starship"
check "grep -q 'brew' '$DOTFILES/mac/.zshrc.local'" "mac zshrc.local sets up homebrew"
check "grep -q 'zoxide' '$DOTFILES/mac/.zshrc.local'" "mac zshrc.local sets up zoxide"
check "grep -q 'local/bin' '$DOTFILES/lxplus/.bashrc.local'" "lxplus bashrc.local adds ~/.local/bin to PATH"
check "grep -q 'zoxide' '$DOTFILES/lxplus/.bashrc.local'" "lxplus bashrc.local sets up zoxide"
check "grep -q 'brew' '$DOTFILES/mac/.bashrc.local'" "mac bashrc.local sets up homebrew"
check "grep -q 'zoxide' '$DOTFILES/mac/.bashrc.local'" "mac bashrc.local sets up zoxide"
check "grep -q 'starship' '$DOTFILES/mac/.bashrc.local'" "mac bashrc.local initializes starship"

# install.sh handles machine detection
check "grep -q 'detect_machine' '$DOTFILES/install.sh'" "install.sh has machine detection"

# ── Pictures (non-stow image storage) ─────────────────────────────────────
section "Pictures directory"

check "[ -d '$DOTFILES/img/warhol' ]" "img/warhol/ exists"
check "[ -d '$DOTFILES/img/warhol/endangered-species' ]" "img/warhol/endangered-species/ exists"
check "[ -d '$DOTFILES/img/warhol/space-fruit' ]" "img/warhol/space-fruit/ exists"
check "[ -d '$DOTFILES/img/warhol/grapes' ]" "img/warhol/grapes/ exists"

# ── Install script sanity ──────────────────────────────────────────────────
section "Install script"

check "grep -q 'command -v stow' '$DOTFILES/install.sh'" "install.sh checks for stow"

# Verify install.sh references all package names
ALL_PACKAGES="bash zsh aliases git vim tmux starship neovim emacs kitty claude"
for pkg in $ALL_PACKAGES; do
    check "grep -q '$pkg' '$DOTFILES/install.sh'" "install.sh references $pkg package"
done

# Verify package list variables
check "grep -q 'SHARED=' '$DOTFILES/install.sh'" "install.sh has SHARED package list"
check "grep -q 'SHARED_GUI=' '$DOTFILES/install.sh'" "install.sh has SHARED_GUI package list"

# ── No hardcoded home paths ────────────────────────────────────────────────
section "Portability"

check "! grep -rn '/Users/' '$DOTFILES/bash/' '$DOTFILES/aliases/' '$DOTFILES/zsh/' '$DOTFILES/git/' '$DOTFILES/vim/' '$DOTFILES/kitty/' '$DOTFILES/install.sh' 2>/dev/null" \
    "no hardcoded /Users/ paths"
check "! grep -rn '/home/' '$DOTFILES/bash/' '$DOTFILES/aliases/' '$DOTFILES/zsh/' '$DOTFILES/git/' '$DOTFILES/vim/' '$DOTFILES/kitty/' '$DOTFILES/install.sh' 2>/dev/null" \
    "no hardcoded /home/ paths"
check "! grep -rEn '~/\.dotfiles|/Users/|/home/' '$DOTFILES/tmux/'*.conf '$DOTFILES/tmux/scripts/' 2>/dev/null" \
    "no hardcoded dotfiles-repo paths in tmux/*.conf or tmux/scripts/ (must resolve TMUX_DOTFILES_DIR dynamically instead)"

# ── Summary ─────────────────────────────────────────────────────────────────
printf "\n\e[1m── Summary ──\e[0m\n"
printf "  \e[32m%d passed\e[0m" "$PASS"
if (( FAIL > 0 )); then
    printf ", \e[31m%d failed\e[0m\n" "$FAIL"
    exit 1
else
    printf ", 0 failed\n"
fi
