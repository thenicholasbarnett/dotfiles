# === prompt_active.sh ===
# Default: lamemode. Switch with: prompt bear, prompt wild, prompt prof, prompt random.

if [ -n "$ZSH_VERSION" ]; then
    unset TMOUT
    unset -f TRAPALRM 2>/dev/null
    unset PS1
    precmd() { :; }
else
    unset PS1
    PROMPT_COMMAND=''
fi
