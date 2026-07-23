# .zshrc

unsetopt BEEP LIST_BEEP HIST_BEEP
setopt MENU_COMPLETE

# Vi keybindings, mirroring `set -o vi` in bash. KEYTIMEOUT shortens the
# normal-mode escape delay from zsh's 400ms default so mode switches don't lag.
bindkey -v
KEYTIMEOUT=1

# Conda (macOS only)
if [[ "$OSTYPE" == darwin* ]]; then
    __conda_setup="$("$HOME/anaconda3/bin/conda" 'shell.zsh' 'hook' 2>/dev/null)"
    if [ $? -eq 0 ]; then
        eval "$__conda_setup"
    else
        if [ -f "$HOME/anaconda3/etc/profile.d/conda.sh" ]; then
            . "$HOME/anaconda3/etc/profile.d/conda.sh"
        else
            export PATH="$HOME/anaconda3/bin:$PATH"
        fi
    fi
    unset __conda_setup
fi

# Source aliases
for f in ~/.config/shell/aliases/*.sh; do
    [ -f "$f" ] && source "$f"
done

# Source functions
for f in ~/.config/shell/functions/*.sh; do
    [ -f "$f" ] && source "$f"
done

export PATH="$HOME/.local/bin:$PATH"

# Starship prompt
if [ -z "$STARSHIP_CONFIG" ] && [ -f "$HOME/.config/starship/starship.toml" ]; then
    export STARSHIP_CONFIG="$HOME/.config/starship/starship.toml"
fi
if command -v starship &>/dev/null; then
    eval "$(starship init zsh)"
fi

# zsh-autosuggestions — fish-like history suggestions as you type
for f in \
    /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
    /usr/local/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
    /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh; do
    [ -f "$f" ] && source "$f" && break
done
bindkey -M emacs '^[[Z' autosuggest-accept
bindkey -M viins '^[[Z' autosuggest-accept

# thefuck — corrects the previous command; double-Esc replaces the current
# buffer with `fuck` and runs it, same trick Oh My Zsh's sudo plugin uses for
# its own [Esc][Esc] binding. thefuck still shows its own confirmation prompt
# (enter/up/down/ctrl-c) before running anything, this just saves typing it out.
if command -v thefuck &>/dev/null; then
    eval "$(thefuck --alias)"
    fuck-command-line() {
        BUFFER="fuck"
        zle accept-line
    }
    zle -N fuck-command-line
    bindkey -M emacs '\e\e' fuck-command-line
    bindkey -M vicmd '\e\e' fuck-command-line
    bindkey -M viins '\e\e' fuck-command-line
fi

# Source machine-local config if present
[ -f ~/.zshrc.local ] && source ~/.zshrc.local

# zsh-syntax-highlighting — must be sourced last, after all other widgets/keybindings
for f in \
    /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
    /usr/local/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
    /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
    [ -f "$f" ] && source "$f" && break
done
