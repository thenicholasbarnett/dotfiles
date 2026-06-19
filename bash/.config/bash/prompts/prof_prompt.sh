# === prof_prompt.sh ===
# Clean two-line prompt: directory path above, > below
# Path only prints after a real command (not on empty enter)

_prof_ran_cmd=1

if [ -n "$ZSH_VERSION" ]; then
    setopt PROMPT_SUBST

    preexec() { _prof_ran_cmd=1; }

    precmd() {
        if (( _prof_ran_cmd )); then
            print -P '%F{75}%~%f'
            _prof_ran_cmd=0
        fi
    }

    PS1='> '

else
    trap '_prof_ran_cmd=1' DEBUG

    _prof_precmd() {
        if (( _prof_ran_cmd )); then
            printf '\e[38;5;75m%s\e[0m\n' "${PWD/#$HOME/\~}"
            _prof_ran_cmd=0
        fi
    }

    PROMPT_COMMAND='_prof_precmd'
    PS1='> '
fi
# === end prof prompt ===
