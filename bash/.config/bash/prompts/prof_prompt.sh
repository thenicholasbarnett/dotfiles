# === prof_prompt.sh ===
# Clean two-line prompt: directory path above, > below
# In zsh, previous prompts in scrollback collapse to just >

if [ -n "$ZSH_VERSION" ]; then
    setopt PROMPT_SUBST
    unset TMOUT
    unset -f TRAPALRM 2>/dev/null

    precmd() { :; }

    PS1=$'\n%F{75}%~%f\n%B%F{218}>%f%b '

    _prof_accept_line() {
        PS1='%B%F{218}>%f%b '
        zle .reset-prompt
        PS1=$'\n%F{75}%~%f\n%B%F{218}>%f%b '
        zle .accept-line
    }
    zle -N accept-line _prof_accept_line

else
    _prof_precmd() {
        printf '\n\e[38;5;75m%s\e[0m\n' "${PWD/#$HOME/\~}"
    }

    PROMPT_COMMAND='_prof_precmd'
    PS1=$'\e[1m\e[38;5;218m>\e[0m '
fi
# === end prof prompt ===
