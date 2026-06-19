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
    _prof_short_dir() {
        local dir="${PWD/#$HOME/\~}"
        local parts
        IFS='/' read -ra parts <<< "$dir"
        local n=${#parts[@]}
        if (( n <= 2 )); then
            printf '%s' "$dir"
        else
            printf '%s/%s' "${parts[$((n-2))]}" "${parts[$((n-1))]}"
        fi
    }

    PS1='\[\e[38;5;75m\]$(_prof_short_dir)\[\e[0m\] \[\e[1m\e[38;5;218m\]>\[\e[0m\] '
    PROMPT_COMMAND=''
fi
# === end prof prompt ===
