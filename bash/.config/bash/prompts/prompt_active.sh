# === prompt_active.sh ===
# Default: lamemode. Switch with bearmode, wildmode, profmode, randommode.

if [ -n "$ZSH_VERSION" ]; then
    unset TMOUT
    unset -f TRAPALRM 2>/dev/null
    PS1="%n@%m %1~ %# "
    precmd() { :; }
else
    PS1='\u@\h \W \$ '
    PROMPT_COMMAND=''
fi
