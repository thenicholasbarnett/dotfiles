# === prompt_active.sh ===
# Default: starship if available, lame mode fallback.
# Switch with: prompt bear, prompt wild, prompt prof, prompt starship, prompt random, prompt lame.

if [ -z "$_ORIG_PS1" ]; then
    if [ -n "$PS1" ]; then
        _ORIG_PS1="$PS1"
    elif [ -n "$ZSH_VERSION" ]; then
        _ORIG_PS1="%m%# "
    else
        _ORIG_PS1="\u@\h \w \$ "
    fi
fi

if [ -z "$STARSHIP_CONFIG" ] && [ -f "$HOME/.config/starship/starship.toml" ]; then
    export STARSHIP_CONFIG="$HOME/.config/starship/starship.toml"
fi

if command -v starship &>/dev/null; then
    source ~/.config/shell/prompts/starship_prompt.sh
else
    if [ -n "$ZSH_VERSION" ]; then
        unset TMOUT
        unset -f TRAPALRM 2>/dev/null
        PS1="$_ORIG_PS1"
        precmd() { :; }
    else
        PS1="$_ORIG_PS1"
        PROMPT_COMMAND=''
    fi
fi
