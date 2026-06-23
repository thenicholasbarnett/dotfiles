# .bashrc

# Source global definitions
if [ -f /etc/bashrc ]; then
    . /etc/bashrc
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

# Source machine-local config if present
[ -f ~/.bashrc.local ] && source ~/.bashrc.local
