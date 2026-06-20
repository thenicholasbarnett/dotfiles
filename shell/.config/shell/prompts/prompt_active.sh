# === prompt_active.sh ===
# Default: lamemode. Switch with: prompt bear, prompt wild, prompt prof, prompt random.

if [ -n "$ZSH_VERSION" ]; then
    unset TMOUT
    unset -f TRAPALRM 2>/dev/null
    PS1="%n@%m %1~ %# "
    precmd() { :; }
else
    PROMPT_COMMAND=''
fi
