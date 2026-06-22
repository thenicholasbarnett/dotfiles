# .zshrc

unsetopt BEEP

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

# Source prompt utilities and active prompt
for f in ~/.config/shell/prompts/*.sh; do
    [[ "$f" == *bear_prompt.sh ]] && continue
    [[ "$f" == *wild_prompt.sh ]] && continue
    [[ "$f" == *prof_prompt.sh ]] && continue
    [[ "$f" == *starship_prompt.sh ]] && continue
    [ -f "$f" ] && source "$f"
done

export PATH="$HOME/.local/bin:$PATH"

# Source machine-local config if present
[ -f ~/.zshrc.local ] && source ~/.zshrc.local
