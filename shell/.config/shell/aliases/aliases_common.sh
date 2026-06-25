# === aliases_common.sh ===
# Aliases that work everywhere (lxplus + mac)

# Navigation
alias ll='ls -lah'
alias la='ls -A'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# Git
alias gs='git status'
alias gp='git push'
alias gl='git log --oneline --graph --decorate'
alias gb='git branch'
alias gd='git diff'
alias ga='git add'
alias gc='git commit -m'

# Safer file operations
alias cp='cp -iv'
alias mv='mv -iv'
alias rm='rm -iv'

# Tmux
alias tt='tmux new-session -A -D -s'
alias td='tmux kill-session -t'
alias ts='tmux ls'

# Misc
alias path='echo $PATH | tr ":" "\n"'
help() {
    local dir="${REFERENCE_SHEETS_DIR:-$HOME/reference}"
    if [ -z "$1" ]; then
        echo ""
        echo "There are reference sheets for:"
        echo ""
        for f in "$dir"/*-reference.txt; do
            [ -f "$f" ] && echo "  $(basename "$f" -reference.txt)"
        done
        echo ""
        echo "Usage: help <topic>"
        return
    fi
    local topic="$1"
    case "$topic" in
        a) topic="alias" ;;
        c) topic="claude" ;;
        n) topic="neovim" ;;
        s) topic="shell" ;;
        t) topic="tmux" ;;
        to) topic="tools" ;;
        v) topic="vim" ;;
        k|keybindings)
            if [ "$(hostname 2>/dev/null || cat /etc/hostname 2>/dev/null)" = "love" ]; then
                topic="keybindings-arch"
            elif [[ "$OSTYPE" == darwin* ]]; then
                topic="keybindings-mac"
            else
                echo "No desktop keybindings on this machine. See: help v (vim), help t (tmux), help s (shell)"
                return 0
            fi
            ;;
    esac
    local file="$dir/$topic-reference.txt"
    if [ -f "$file" ]; then
        cat "$file"
    else
        echo "No reference sheet for '$1'. Run 'help' to see available topics."
        return 1
    fi
}

# head/tail shortcuts — bare h/t default to 20 lines
alias h='head -n 20'
alias t='tail -n 20'

# head/tail by number — t50 file.log → tail -n 50 file.log
#                        h20 file.cpp → head -n 20 file.cpp
# Stored as a helper so both bash and zsh handlers can call it
_ht_cmd() {
    local cmd="$1"; shift
    if [[ "$cmd" =~ ^(t|tail)([0-9]+)$ ]]; then
        local n="${BASH_REMATCH[2]:-${match[2]}}"
        tail -n "$n" "$@"
        return 0
    elif [[ "$cmd" =~ ^(h|head)([0-9]+)$ ]]; then
        local n="${BASH_REMATCH[2]:-${match[2]}}"
        head -n "$n" "$@"
        return 0
    fi
    return 1
}

_clip() {
    if command -v wl-copy &>/dev/null; then wl-copy
    elif command -v pbcopy &>/dev/null; then pbcopy
    elif command -v xclip &>/dev/null; then xclip -selection clipboard
    else echo "no clipboard tool found" >&2; return 1
    fi
}

clip() { _clip; }

kk() {
    if [ $# -eq 0 ]; then
        fc -l -n -1 -1 | sed 's/^[[:space:]]*//' | _clip
    elif [ $# -eq 1 ]; then
        fc -l -n -"$1" -"$1" | sed 's/^[[:space:]]*//' | _clip
    else
        local hi=$1 lo=$2
        if [ "$lo" -gt "$hi" ]; then local tmp=$hi; hi=$lo; lo=$tmp; fi
        fc -l -n -"$hi" -"$lo" | sed 's/^[[:space:]]*//' | _clip
    fi
}

_kk_cmd() {
    local cmd="$1"
    if [[ "$cmd" =~ ^kk([0-9]+)$ ]]; then
        command -v wl-copy &>/dev/null || command -v pbcopy &>/dev/null || return 1
        local n="${BASH_REMATCH[1]:-${match[1]}}"
        kk "$n"
        return 0
    fi
    return 1
}

# Prompt switching
prompt() {
    case "$1" in
        b|bear)
            [ -n "$ZSH_VERSION" ] && zle -A .accept-line accept-line 2>/dev/null
            source ~/.config/shell/prompts/bear_prompt.sh
            ;;
        w|wild)
            [ -n "$ZSH_VERSION" ] && zle -A .accept-line accept-line 2>/dev/null
            source ~/.config/shell/prompts/wild_prompt.sh
            ;;
        p|prof)
            source ~/.config/shell/prompts/prof_prompt.sh
            ;;
        s|starship)
            [ -n "$ZSH_VERSION" ] && zle -A .accept-line accept-line 2>/dev/null
            source ~/.config/shell/prompts/starship_prompt.sh
            ;;
        r|random)
            [ -n "$ZSH_VERSION" ] && zle -A .accept-line accept-line 2>/dev/null
            local _prompts=(
                ~/.config/shell/prompts/bear_prompt.sh
                ~/.config/shell/prompts/wild_prompt.sh
                ~/.config/shell/prompts/prof_prompt.sh
                ~/.config/shell/prompts/starship_prompt.sh
            )
            local _pick=$(( RANDOM % ${#_prompts[@]} ))
            [ -n "$ZSH_VERSION" ] && _pick=$(( _pick + 1 ))
            source "${_prompts[$_pick]}"
            ;;
        l|lame)
            if [ -n "$ZSH_VERSION" ]; then
                zle -A .accept-line accept-line 2>/dev/null
                unset TMOUT
                unset -f TRAPALRM 2>/dev/null
                PS1="$_ORIG_PS1"
                precmd() { :; }
            else
                PS1="$_ORIG_PS1"
                PROMPT_COMMAND=''
            fi
            unset _bear_state _bear_color _bear_ear_color _bear_green _bear_pos \
                  _bear_split _bear_count _bear_exit _bear_interval
            unset _wild_state _wild_color _wild_pos _wild_split _wild_dir_hue \
                  _wild_count _wild_exit _wild_interval _wild_face_left
            ;;
        *)
            echo "Usage: prompt {b|bear|w|wild|p|prof|s|starship|r|random|l|lame}"
            return 1
            ;;
    esac
}
