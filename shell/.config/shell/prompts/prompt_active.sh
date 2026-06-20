# === prompt_active.sh ===
# Default: lamemode. Switch with: prompt bear, prompt wild, prompt prof, prompt random.

if [ -z "$_ORIG_PS1" ]; then
    if [ -n "$PS1" ]; then
        _ORIG_PS1="$PS1"
    elif [ -n "$ZSH_VERSION" ]; then
        _ORIG_PS1="%m%# "
    else
        _ORIG_PS1="\u@\h \w \$ "
    fi
fi

if [ -n "$ZSH_VERSION" ]; then
    unset TMOUT
    unset -f TRAPALRM 2>/dev/null
    PS1="$_ORIG_PS1"
    precmd() { :; }
else
    PS1="$_ORIG_PS1"
    PROMPT_COMMAND=''
fi
