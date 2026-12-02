#!/usr/bin/env bash
# install.sh — symlink dotfiles into place (stow or manual fallback)
# Works on lxplus (AFS), macOS, and Arch Linux
#
# Usage:
#   ./install.sh          # auto-detect machine and stow portable + machine package
#   ./install.sh arch     # force a specific machine package
#   ./install.sh debian
#   ./install.sh mac
#   ./install.sh lxplus
#   ./install.sh none     # portable packages only, skip machine-specific

set -e

DOTFILES="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$DOTFILES"

# ── Package lists ──────────────────────────────────────────────────────────
SHARED="bash zsh aliases git vim tmux starship neovim ssh claude"
SHARED_GUI="kitty"

# ── Detect machine ─────────────────────────────────────────────────────────
_get_hostname() {
    if command -v hostname &>/dev/null; then
        hostname
    elif [ -f /etc/hostname ]; then
        cat /etc/hostname
    else
        echo ""
    fi
}

detect_machine() {
    if [ -n "$1" ]; then
        echo "$1"
    elif [ "$(_get_hostname)" = "love" ] && [ -f /etc/debian_version ]; then
        echo "debian"
    elif [ "$(_get_hostname)" = "love" ]; then
        echo "arch"
    elif [[ "$OSTYPE" == darwin* ]]; then
        echo "mac"
    elif hostname -f 2>/dev/null | grep -q '\.cern\.ch$'; then
        echo "lxplus"
    else
        echo ""
    fi
}

MACHINE="$(detect_machine "${1:-}")"

echo "Installing dotfiles from $DOTFILES..."
if [ -n "$MACHINE" ] && [ "$MACHINE" != "none" ]; then
    echo "  Machine: $MACHINE"
fi

# ── Ensure man is available ────────────────────────────────────────────────
# Mac ships man as part of the base OS, and lxplus (real RHEL, no sudo/package
# manager for the user) ships it too — this only ever has teeth on Arch, where
# man-db/man-pages aren't part of the base group and are easy to end up without.
if ! command -v man &>/dev/null; then
    if [ "$MACHINE" = "arch" ]; then
        echo "  man not found — installing man-db + man-pages..."
        sudo pacman -S --needed man-db man-pages
    elif [ "$MACHINE" = "debian" ]; then
        echo "  man not found — installing man-db + manpages..."
        sudo apt install -y man-db manpages
    else
        echo "  man not found and can't be installed automatically on this machine"
    fi
fi

# Remove old symlinks that predate stow or the new structure
echo "  Clearing old symlinks..."
for f in \
    "$HOME/.config/bash/aliases_common.sh" \
    "$HOME/.config/bash/aliases_lxplus.sh" \
    "$HOME/.config/bash/aliases_local.sh" \
    "$HOME/.config/bash/aliases_mac.sh" \
    "$HOME/.config/bash/bear_prompt.sh" \
    "$HOME/.config/bash/wild_prompt.sh" \
    "$HOME/.config/bash/prompt_utils.sh" \
    "$HOME/.config/bash/prompt_active.sh" \
    "$HOME/.config/bash/aliases/aliases_common.sh" \
    "$HOME/.config/bash/aliases/aliases_lxplus.sh" \
    "$HOME/.config/bash/aliases/aliases_local.sh" \
    "$HOME/.config/bash/aliases/aliases_mac.sh" \
    "$HOME/.config/bash/prompts/bear_prompt.sh" \
    "$HOME/.config/bash/prompts/wild_prompt.sh" \
    "$HOME/.config/bash/prompts/prompt_utils.sh" \
    "$HOME/.config/bash/prompts/prompt_active.sh" \
    "$HOME/.config/shell/aliases/aliases_arch.sh" \
    "$HOME/.config/shell/aliases/aliases_common.sh" \
    "$HOME/.config/shell/aliases/aliases_lxplus.sh" \
    "$HOME/.config/shell/aliases/aliases_mac.sh" \
    "$HOME/.config/shell/aliases/aliases_not_lxplus.sh" \
    "$HOME/.config/shell/prompts/bear_prompt.sh" \
    "$HOME/.config/shell/prompts/wild_prompt.sh" \
    "$HOME/.config/shell/prompts/prof_prompt.sh" \
    "$HOME/.config/shell/prompts/prompt_utils.sh" \
    "$HOME/.config/shell/prompts/prompt_active.sh" \
    "$HOME/.config/shell/prompts/starship_prompt.sh" \
    "$HOME/.gitconfig" \
    "$HOME/.gitignore_global"
do
    [ -L "$f" ] && rm "$f" && echo "    removed $f"
done

# Back up existing rc files that would conflict with stow
for f in "$HOME/.bash_profile" "$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.vimrc" "$HOME/.gitconfig" "$HOME/.tmux.conf" "$HOME/.zshrc.local" "$HOME/.bashrc.local"; do
    if [ -f "$f" ] && [ ! -L "$f" ]; then
        mv "$f" "${f}.bak"
        echo "    backed up $f → ${f}.bak"
    fi
done

mkdir -p "$HOME/.config/shell/aliases" "$HOME/.config/shell/functions" \
         "$HOME/.config/git" "$HOME/.config/nvim" "$HOME/.config/starship"
# real ~/.ssh dir, not a stow-folded link into the repo, so new keys never land in git
mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"

if command -v stow &>/dev/null; then
    # ── Shared packages (all machines) ─────────────────────────────────────
    for pkg in $SHARED; do
        stow --target="$HOME" --restow "$pkg"
        echo "  Stowed: $pkg"
    done

    # ── GUI packages (skipped on lxplus — no graphical session) ────────────
    if [ "$MACHINE" != "lxplus" ]; then
        mkdir -p "$HOME/.config/kitty"
        mkdir -p "$HOME/.local/bin"
        for pkg in $SHARED_GUI; do
            stow --target="$HOME" --restow "$pkg"
            echo "  Stowed: $pkg"
        done
    fi

    # ── Machine-specific package ───────────────────────────────────────────
    if [ -n "$MACHINE" ] && [ "$MACHINE" != "none" ] && [ -d "$DOTFILES/$MACHINE" ]; then
        if [ "$MACHINE" = "arch" ]; then
            mkdir -p "$HOME/.config/hypr" "$HOME/.config/waybar" "$HOME/.config/wofi" \
                     "$HOME/.config/mako" "$HOME/.config/eww" "$HOME/.local/bin"
        fi
        stow --target="$HOME" --restow "$MACHINE"
        echo "  Stowed: $MACHINE"
    fi
else
    # ── Manual fallback (no stow — e.g. lxplus/AFS) ───────────────────────
    echo "  stow not found — falling back to manual symlinks"

    # Shared packages
    ln -sf "$DOTFILES/bash/.bash_profile" "$HOME/.bash_profile"
    ln -sf "$DOTFILES/bash/.bashrc" "$HOME/.bashrc"
    ln -sf "$DOTFILES/bash/.inputrc" "$HOME/.inputrc"
    for f in "$DOTFILES"/aliases/.config/shell/aliases/*.sh; do
        ln -sf "$f" "$HOME/.config/shell/aliases/$(basename "$f")"
    done
    ln -sf "$DOTFILES/zsh/.zshrc" "$HOME/.zshrc"
    mkdir -p "$HOME/.config/git"
    ln -sf "$DOTFILES/git/.config/git/config" "$HOME/.config/git/config"
    ln -sf "$DOTFILES/git/.config/git/ignore" "$HOME/.config/git/ignore"
    ln -sf "$DOTFILES/vim/.vimrc" "$HOME/.vimrc"
    ln -sf "$DOTFILES/tmux/.tmux.conf" "$HOME/.tmux.conf"
    mkdir -p "$HOME/.config/starship" "$HOME/.config/shell/functions"
    for f in "$DOTFILES"/starship/.config/starship/*.toml; do
        ln -sf "$f" "$HOME/.config/starship/$(basename "$f")"
    done
    for f in "$DOTFILES"/starship/.config/shell/functions/*.sh; do
        ln -sf "$f" "$HOME/.config/shell/functions/$(basename "$f")"
    done
    mkdir -p "$HOME/.config/nvim"
    ln -sf "$DOTFILES/neovim/.config/nvim/init.lua" "$HOME/.config/nvim/init.lua"
    mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
    ln -sf "$DOTFILES/ssh/.ssh/config" "$HOME/.ssh/config"
    mkdir -p "$HOME/.claude"
    ln -sf "$DOTFILES/claude/.claude/statusline-command.sh" "$HOME/.claude/statusline-command.sh"
    echo "  Linked: bash, aliases, zsh, git, vim, tmux, starship, neovim, ssh, claude"

    # GUI packages (skipped on lxplus)
    if [ "$MACHINE" != "lxplus" ]; then
        mkdir -p "$HOME/.config/kitty" "$HOME/.local/bin"
        ln -sf "$DOTFILES/kitty/.config/kitty/kitty.conf" "$HOME/.config/kitty/kitty.conf"
        ln -sf "$DOTFILES/kitty/.local/bin/kitty-random" "$HOME/.local/bin/kitty-random"
        ln -sf "$DOTFILES/kitty/.local/bin/kitty-cycle-theme" "$HOME/.local/bin/kitty-cycle-theme"
        echo "  Linked: kitty"

        # Themes for kitty-random / kitty-cycle-theme (needs kitty + network)
        if command -v kitty >/dev/null 2>&1; then
            mkdir -p "$HOME/.config/kitty/themes"
            for theme in "Tokyo Night" "Catppuccin-Frappe" "Gruvbox Dark Soft" "Rosé Pine"; do
                file="$HOME/.config/kitty/themes/$(echo "$theme" | tr ' ' '-' | sed 's/é/e/').conf"
                [ -s "$file" ] && continue
                kitty +kitten themes --dump-theme "$theme" > "$file" 2>/dev/null \
                    || { rm -f "$file"; echo "  Warning: could not fetch kitty theme '$theme'"; }
            done
            if [ ! -e "$HOME/.config/kitty/current-theme.conf" ] && [ -s "$HOME/.config/kitty/themes/Catppuccin-Frappe.conf" ]; then
                cp "$HOME/.config/kitty/themes/Catppuccin-Frappe.conf" "$HOME/.config/kitty/current-theme.conf"
            fi
            echo "  Installed: kitty themes"
        fi
    fi

    # Machine-specific package
    if [ -n "$MACHINE" ] && [ "$MACHINE" != "none" ]; then
        if [ "$MACHINE" = "arch" ]; then
            mkdir -p "$HOME/.config/hypr" "$HOME/.config/waybar" "$HOME/.config/wofi" \
                     "$HOME/.config/mako" "$HOME/.config/eww" "$HOME/.local/bin"
            for f in "$DOTFILES"/arch/.config/hypr/*; do
                ln -sf "$f" "$HOME/.config/hypr/$(basename "$f")"
            done
            for f in "$DOTFILES"/arch/.config/waybar/*; do
                ln -sf "$f" "$HOME/.config/waybar/$(basename "$f")"
            done
            for f in "$DOTFILES"/arch/.config/wofi/*; do
                ln -sf "$f" "$HOME/.config/wofi/$(basename "$f")"
            done
            ln -sf "$DOTFILES/arch/.config/mako/config" "$HOME/.config/mako/config"
            for f in "$DOTFILES"/arch/.config/eww/*; do
                ln -sf "$f" "$HOME/.config/eww/$(basename "$f")"
            done
            for f in "$DOTFILES"/arch/.local/bin/*; do
                ln -sf "$f" "$HOME/.local/bin/$(basename "$f")"
            done
        fi
        if [ "$MACHINE" = "debian" ]; then
            mkdir -p "$HOME/.config/i3"
            ln -sf "$DOTFILES/debian/.config/i3/config" "$HOME/.config/i3/config"
            ln -sfn "$DOTFILES/debian/.config/polybar" "$HOME/.config/polybar"
        fi
        if [ -f "$DOTFILES/$MACHINE/.bashrc.local" ]; then
            ln -sf "$DOTFILES/$MACHINE/.bashrc.local" "$HOME/.bashrc.local"
        elif [ -f "$DOTFILES/$MACHINE/.zshrc.local" ]; then
            ln -sf "$DOTFILES/$MACHINE/.zshrc.local" "$HOME/.zshrc.local"
        fi
        echo "  Linked: $MACHINE"
    fi
fi

# ── Claude Code status line ────────────────────────────────────────────────
# Merged into settings.json rather than stowing it: Claude Code rewrites that
# file itself (/config, model settings), which would clobber a symlink.
CLAUDE_SETTINGS="$HOME/.claude/settings.json"
if command -v jq >/dev/null 2>&1; then
    mkdir -p "$HOME/.claude"
    [ -s "$CLAUDE_SETTINGS" ] || echo '{}' > "$CLAUDE_SETTINGS"
    tmp=$(mktemp)
    if jq '.statusLine = {"type": "command", "command": "bash ~/.claude/statusline-command.sh"}' \
            "$CLAUDE_SETTINGS" > "$tmp"; then
        cat "$tmp" > "$CLAUDE_SETTINGS"
        echo "  Set: Claude Code statusLine"
    else
        echo "  Warning: $CLAUDE_SETTINGS is not valid JSON, statusLine not set"
    fi
    rm -f "$tmp"
else
    echo "  Skipped: Claude Code statusLine (needs jq)"
fi

echo ""

# ── Offer to run the matching install-tools.sh ─────────────────────────────
# Not auto-run unconditionally: it can need sudo (arch, a full pacman pass +
# AUR builds) or hit the network (lxplus, static binary downloads), which
# would be a surprising side effect of "just re-stow my dotfiles". Asking
# keeps it visible and impossible to forget, without doing either silently.
if [ -n "$MACHINE" ] && [ "$MACHINE" != "none" ] && [ -f "$DOTFILES/$MACHINE/install-tools.sh" ]; then
    if [ -t 0 ]; then
        read -r -p "Run $MACHINE/install-tools.sh now? [Y/n] " REPLY
    else
        REPLY="n"
    fi
    case "$REPLY" in
        [nN]*)
            echo "Skipped. Run it yourself later: $DOTFILES/$MACHINE/install-tools.sh"
            ;;
        *)
            bash "$DOTFILES/$MACHINE/install-tools.sh"
            ;;
    esac
    echo ""
fi

printf "Done! Run: \e[1;97;44msource ~/.bashrc\e[0m or \e[1;97;44msource ~/.zshrc\e[0m\n"
