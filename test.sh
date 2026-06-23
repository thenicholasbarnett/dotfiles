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
    shell/.config/shell/aliases/aliases_arch.sh
    shell/.config/shell/aliases/aliases_common.sh
    shell/.config/shell/aliases/aliases_lxplus.sh
    shell/.config/shell/aliases/aliases_mac.sh
    shell/.config/shell/aliases/aliases_not_lxplus.sh
    shell/.config/shell/prompts/bear_prompt.sh
    shell/.config/shell/prompts/wild_prompt.sh
    shell/.config/shell/prompts/prof_prompt.sh
    shell/.config/shell/prompts/prompt_utils.sh
    shell/.config/shell/prompts/prompt_active.sh
    zsh/.zshrc
    git/.gitconfig
    vim/.vimrc
)
for f in "${EXPECTED_FILES[@]}"; do
    check "[ -f '$DOTFILES/$f' ]" "$f exists"
done

check "[ -x '$DOTFILES/install.sh' ]" "install.sh is executable"

# ── Shell syntax ────────────────────────────────────────────────────────────
section "Shell syntax (bash -n)"

SHELL_FILES=(
    install.sh
    bash/.bashrc
    shell/.config/shell/aliases/aliases_arch.sh
    shell/.config/shell/aliases/aliases_lxplus.sh
    shell/.config/shell/aliases/aliases_mac.sh
    shell/.config/shell/aliases/aliases_not_lxplus.sh
    shell/.config/shell/prompts/bear_prompt.sh
    shell/.config/shell/prompts/wild_prompt.sh
    shell/.config/shell/prompts/prompt_utils.sh
)
for f in "${SHELL_FILES[@]}"; do
    check "bash -n '$DOTFILES/$f' 2>/dev/null" "$f parses cleanly"
done
# These files use zsh-only syntax (precmd() {}, zle) inside ZSH_VERSION guards —
# skip bash -n, verify they parse under zsh instead
ZSH_ONLY_FILES=(
    shell/.config/shell/aliases/aliases_common.sh
    shell/.config/shell/prompts/prof_prompt.sh
    zsh/.zshrc
)
for f in "${ZSH_ONLY_FILES[@]}"; do
    check "zsh -n '$DOTFILES/$f' 2>/dev/null" "$f parses cleanly (zsh — has zsh-only syntax)"
done

# ── Alias definitions ──────────────────────────────────────────────────────
section "Alias definitions"

COMMON_ALIASES=(ll la gs gp gl gb gd ga gc tt td ts path)
for a in "${COMMON_ALIASES[@]}"; do
    check "grep -q \"alias ${a}=\" '$DOTFILES/shell/.config/shell/aliases/aliases_common.sh'" \
        "common alias '$a' defined"
done

NOT_LXPLUS_ALIASES=(lxp lxplus)
for a in "${NOT_LXPLUS_ALIASES[@]}"; do
    check "grep -q \"alias ${a}=\\|alias '${a}'=\" '$DOTFILES/shell/.config/shell/aliases/aliases_not_lxplus.sh'" \
        "not-lxplus alias '$a' defined"
done

MAC_ALIASES=(code showfiles hidefiles pbp pbc brewup)
for a in "${MAC_ALIASES[@]}"; do
    check "grep -q \"alias ${a}=\\|alias '${a}'=\" '$DOTFILES/shell/.config/shell/aliases/aliases_mac.sh'" \
        "mac alias '$a' defined"
done

LXPLUS_ALIASES=(cms scrab voms work group condorq condorstat condorlog)
for a in "${LXPLUS_ALIASES[@]}"; do
    check "grep -qE \"alias ['\\\"]?${a}['\\\"]?=\" '$DOTFILES/shell/.config/shell/aliases/aliases_lxplus.sh'" \
        "lxplus alias '$a' defined"
done

# ── Platform guards ───────────────────────────────────────────────────────
section "Platform guards"

check "head -5 '$DOTFILES/shell/.config/shell/aliases/aliases_arch.sh' | grep -q 'return'" \
    "arch aliases have platform guard"
check "head -5 '$DOTFILES/shell/.config/shell/aliases/aliases_lxplus.sh' | grep -q 'return'" \
    "lxplus aliases have platform guard"
check "head -5 '$DOTFILES/shell/.config/shell/aliases/aliases_mac.sh' | grep -q 'return'" \
    "mac aliases have platform guard"
check "head -5 '$DOTFILES/shell/.config/shell/aliases/aliases_not_lxplus.sh' | grep -q 'return'" \
    "not-lxplus aliases have platform guard"

# ── Function definitions ───────────────────────────────────────────────────
section "Function definitions"

COMMON_FUNCTIONS=(_ht_cmd prompt help)
for fn in "${COMMON_FUNCTIONS[@]}"; do
    check "grep -q '${fn}()' '$DOTFILES/shell/.config/shell/aliases/aliases_common.sh'" \
        "function '$fn' in aliases_common.sh"
done

check "grep -q '_lxp_ssh()' '$DOTFILES/shell/.config/shell/aliases/aliases_not_lxplus.sh'" \
    "function '_lxp_ssh' in aliases_not_lxplus.sh"
check "grep -q 'command_not_found_handle()' '$DOTFILES/shell/.config/shell/aliases/aliases_not_lxplus.sh'" \
    "function 'command_not_found_handle' in aliases_not_lxplus.sh"
check "grep -q 'command_not_found_handler()' '$DOTFILES/shell/.config/shell/aliases/aliases_not_lxplus.sh'" \
    "function 'command_not_found_handler' in aliases_not_lxplus.sh (zsh)"

BEAR_FUNCTIONS=(_pick_bear_interval _drift_green _gaussian_split _pick_bear_pos _pick_bear
                _bear_get_face _bear_get_eye_char _bear_green_color _bear_body_color _bear_ear_accent)
for fn in "${BEAR_FUNCTIONS[@]}"; do
    check "grep -q '${fn}()' '$DOTFILES/shell/.config/shell/prompts/bear_prompt.sh'" \
        "function '$fn' in bear_prompt.sh"
done

WILD_FUNCTIONS=(_pick_interval _pick_wild _wild_get_face _wild_dir_color
                _wild_eye_color_val _wild_gaussian_split)
for fn in "${WILD_FUNCTIONS[@]}"; do
    check "grep -q '${fn}()' '$DOTFILES/shell/.config/shell/prompts/wild_prompt.sh'" \
        "function '$fn' in wild_prompt.sh"
done

check "grep -q 'parse_git_branch()' '$DOTFILES/shell/.config/shell/prompts/prompt_utils.sh'" \
    "function 'parse_git_branch' in prompt_utils.sh"

# ── Bear prompt face pool ──────────────────────────────────────────────────
section "Bear prompt face pool"

BEAR_POOL_SIZE=$(grep '_BEAR_POOL_SIZE=' "$DOTFILES/shell/.config/shell/prompts/bear_prompt.sh" | head -1 | grep -o '[0-9]*')
BEAR_FACE_CASES=$(sed -n '/_bear_get_face/,/esac/p' "$DOTFILES/shell/.config/shell/prompts/bear_prompt.sh" \
    | grep -oE '[0-9]+\)' | wc -l | tr -d ' ')
check "(( BEAR_FACE_CASES >= BEAR_POOL_SIZE ))" \
    "bear face pool covers all $BEAR_POOL_SIZE states ($BEAR_FACE_CASES case entries)"

# ── Wild prompt face pool ──────────────────────────────────────────────────
section "Wild prompt face pool"

WILD_POOL_SIZE=$(grep '_WILD_POOL_SIZE=' "$DOTFILES/shell/.config/shell/prompts/wild_prompt.sh" | head -1 | grep -o '[0-9]*')
WILD_FACE_CASES=$(sed -n '/_wild_get_face/,/esac/p' "$DOTFILES/shell/.config/shell/prompts/wild_prompt.sh" \
    | grep -oE '[0-9]+\)' | wc -l | tr -d ' ')
check "(( WILD_FACE_CASES >= WILD_POOL_SIZE ))" \
    "wild face pool covers all $WILD_POOL_SIZE states ($WILD_FACE_CASES case entries)"

# ── Git config ─────────────────────────────────────────────────────────────
section "Git config"

check "grep -q '^\[user\]' '$DOTFILES/git/.gitconfig'" "git config has [user] section"
check "grep -q 'name = ' '$DOTFILES/git/.gitconfig'" "git config has user.name"
check "grep -q 'email = ' '$DOTFILES/git/.gitconfig'" "git config has user.email"
check "grep -q '^\[core\]' '$DOTFILES/git/.gitconfig'" "git config has [core] section"
check "grep -q '^\[alias\]' '$DOTFILES/git/.gitconfig'" "git config has [alias] section"
check "grep -q 'defaultBranch = main' '$DOTFILES/git/.gitconfig'" "default branch is main"

# ── Vim config ─────────────────────────────────────────────────────────────
section "Vim config"

check "grep -q 'set number' '$DOTFILES/vim/.vimrc'" "vim has line numbers"

# ── Stow structure ─────────────────────────────────────────────────────────
section "Stow package structure"

check "[ -f '$DOTFILES/bash/.bashrc' ]" "bash package has .bashrc at root (stow-ready)"
check "[ -d '$DOTFILES/shell' ]" "shell package directory exists"
check "[ -d '$DOTFILES/shell/.config/shell/aliases' ]" "shell package has aliases/ (stow-ready)"
check "[ -d '$DOTFILES/shell/.config/shell/prompts' ]" "shell package has prompts/ (stow-ready)"
check "[ -d '$DOTFILES/zsh' ]" "zsh package directory exists"
check "[ -f '$DOTFILES/zsh/.zshrc' ]" "zsh package has .zshrc at root (stow-ready)"
check "[ -d '$DOTFILES/git' ]" "git package directory exists"
check "[ -f '$DOTFILES/git/.gitconfig' ]" "git package has .gitconfig at root (stow-ready)"
check "[ -d '$DOTFILES/vim' ]" "vim package directory exists"
check "[ -f '$DOTFILES/vim/.vimrc' ]" "vim package has .vimrc at root (stow-ready)"
check "[ -d '$DOTFILES/reference-txt' ]" "reference-txt package directory exists"
check "[ -d '$DOTFILES/reference-txt/reference-txt' ]" "reference-txt package has reference-txt/ (stow-ready)"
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
              border-colors video-wallpaper-pick video-wallpaper-pick-eww ref power-menu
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

# ── Shell script syntax (new scripts) ─────────────────────────────────────
section "Script syntax (new)"

check "bash -n '$DOTFILES/kitty/.local/bin/kitty-random' 2>/dev/null" "kitty-random parses cleanly"
for s in "${ARCH_SCRIPTS[@]}"; do
    check "bash -n '$DOTFILES/arch/.local/bin/$s' 2>/dev/null" "arch/$s parses cleanly"
done

# ── Machine packages ──────────────────────────────────────────────────────
section "Machine packages"

MACHINE_PACKAGES=(arch mac lxplus)
for m in "${MACHINE_PACKAGES[@]}"; do
    check "[ -d '$DOTFILES/$m' ]" "$m/ package directory exists"
    if [ "$m" = "lxplus" ]; then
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

# Machine-specific content checks
check "grep -q 'zoxide' '$DOTFILES/arch/.zshrc.local'" "arch zshrc.local sets up zoxide"
check "grep -q 'starship' '$DOTFILES/arch/.zshrc.local'" "arch zshrc.local sets up starship"
check "grep -q 'brew' '$DOTFILES/mac/.zshrc.local'" "mac zshrc.local sets up homebrew"
check "grep -q 'zoxide' '$DOTFILES/mac/.zshrc.local'" "mac zshrc.local sets up zoxide"
check "grep -q 'local/bin' '$DOTFILES/lxplus/.bashrc.local'" "lxplus bashrc.local adds ~/.local/bin to PATH"
check "grep -q 'zoxide' '$DOTFILES/lxplus/.bashrc.local'" "lxplus bashrc.local sets up zoxide"

# install.sh handles machine detection
check "grep -q 'detect_machine' '$DOTFILES/install.sh'" "install.sh has machine detection"

# ── Reference sheets ─────────────────────────────────────────────────────
section "Reference sheets"

REFERENCE_SHEETS=(shell vim tmux alias claude keybindings-arch keybindings-mac neovim)
for rs in "${REFERENCE_SHEETS[@]}"; do
    check "[ -f '$DOTFILES/reference-txt/reference-txt/${rs}-reference.txt' ]" \
        "${rs}-reference.txt exists in package"
done

if [ -d "$HOME/reference-txt" ]; then
    for rs in "${REFERENCE_SHEETS[@]}"; do
        check "[ -f '$HOME/reference-txt/${rs}-reference.txt' ]" \
            "${rs}-reference.txt installed to ~/reference-txt/"
    done
fi

# Verify help function has machine-specific keybindings detection
check "grep -q 'keybindings-arch' '$DOTFILES/shell/.config/shell/aliases/aliases_common.sh'" \
    "help function has keybindings-arch detection"
check "grep -q 'keybindings-mac' '$DOTFILES/shell/.config/shell/aliases/aliases_common.sh'" \
    "help function has keybindings-mac detection"

# ── Pictures (non-stow image storage) ─────────────────────────────────────
section "Pictures directory"

check "[ -d '$DOTFILES/pictures/warhol' ]" "pictures/warhol/ exists"
check "[ -d '$DOTFILES/pictures/warhol/endangered-species' ]" "pictures/warhol/endangered-species/ exists"
check "[ -d '$DOTFILES/pictures/warhol/space-fruit' ]" "pictures/warhol/space-fruit/ exists"
check "[ -d '$DOTFILES/pictures/warhol/grapes' ]" "pictures/warhol/grapes/ exists"

# ── Install script sanity ──────────────────────────────────────────────────
section "Install script"

check "grep -q 'command -v stow' '$DOTFILES/install.sh'" "install.sh checks for stow"

# Verify install.sh references all package names
ALL_PACKAGES="bash zsh shell git vim tmux starship reference-txt neovim kitty"
for pkg in $ALL_PACKAGES; do
    check "grep -q '$pkg' '$DOTFILES/install.sh'" "install.sh references $pkg package"
done

# Verify package list variables
check "grep -q 'SHARED=' '$DOTFILES/install.sh'" "install.sh has SHARED package list"
check "grep -q 'SHARED_GUI=' '$DOTFILES/install.sh'" "install.sh has SHARED_GUI package list"

# ── Prompt mode switching ──────────────────────────────────────────────────
section "Prompt mode switching"

check "grep -q 'bear_prompt.sh' '$DOTFILES/shell/.config/shell/aliases/aliases_common.sh'" \
    "prompt function references bear_prompt.sh"
check "grep -q 'wild_prompt.sh' '$DOTFILES/shell/.config/shell/aliases/aliases_common.sh'" \
    "prompt function references wild_prompt.sh"
check "grep -q 'prof_prompt.sh' '$DOTFILES/shell/.config/shell/aliases/aliases_common.sh'" \
    "prompt function references prof_prompt.sh"

# ── Dual shell support ─────────────────────────────────────────────────────
section "Dual shell support (bash + zsh)"

check "grep -q 'ZSH_VERSION' '$DOTFILES/shell/.config/shell/prompts/bear_prompt.sh'" \
    "bear_prompt.sh handles zsh"
check "grep -q 'PROMPT_COMMAND' '$DOTFILES/shell/.config/shell/prompts/bear_prompt.sh'" \
    "bear_prompt.sh handles bash"
check "grep -q 'ZSH_VERSION' '$DOTFILES/shell/.config/shell/prompts/wild_prompt.sh'" \
    "wild_prompt.sh handles zsh"
check "grep -q 'PROMPT_COMMAND' '$DOTFILES/shell/.config/shell/prompts/wild_prompt.sh'" \
    "wild_prompt.sh handles bash"
check "grep -q 'ZSH_VERSION' '$DOTFILES/shell/.config/shell/prompts/prof_prompt.sh'" \
    "prof_prompt.sh handles zsh"
check "grep -q 'PROMPT_COMMAND' '$DOTFILES/shell/.config/shell/prompts/prof_prompt.sh'" \
    "prof_prompt.sh handles bash"
check "grep -q 'ZSH_VERSION' '$DOTFILES/shell/.config/shell/prompts/prompt_utils.sh'" \
    "prompt_utils.sh guards bash-only options"

# ── No hardcoded home paths ────────────────────────────────────────────────
section "Portability"

check "! grep -rn '/Users/' '$DOTFILES/bash/' '$DOTFILES/shell/' '$DOTFILES/zsh/' '$DOTFILES/git/' '$DOTFILES/vim/' '$DOTFILES/kitty/' '$DOTFILES/install.sh' 2>/dev/null" \
    "no hardcoded /Users/ paths"
check "! grep -rn '/home/' '$DOTFILES/bash/' '$DOTFILES/shell/' '$DOTFILES/zsh/' '$DOTFILES/git/' '$DOTFILES/vim/' '$DOTFILES/kitty/' '$DOTFILES/install.sh' 2>/dev/null" \
    "no hardcoded /home/ paths"

# ── Summary ─────────────────────────────────────────────────────────────────
printf "\n\e[1m── Summary ──\e[0m\n"
printf "  \e[32m%d passed\e[0m" "$PASS"
if (( FAIL > 0 )); then
    printf ", \e[31m%d failed\e[0m\n" "$FAIL"
    exit 1
else
    printf ", 0 failed\n"
fi
