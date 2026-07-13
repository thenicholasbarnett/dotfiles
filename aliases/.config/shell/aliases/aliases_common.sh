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

# Scratch tmux session — auto-named scratch/scratch0/scratch1/..., self-destructs
# on detach, lives on its own socket. Optionally pass a conf file to test: tmux-scratch ~/some.conf
tmux-scratch() {
    local conf="$1"
    local name="scratch"
    local i=0
    while tmux -L scratch has-session -t "$name" 2>/dev/null; do
        name="scratch$i"
        i=$((i + 1))
    done
    if [ -n "$conf" ]; then
        tmux -L scratch new-session -d -s "$name" -f "$conf"
    else
        tmux -L scratch new-session -d -s "$name"
    fi
    tmux -L scratch set-hook -t "$name" client-detached "kill-session -t '$name'"
    tmux -L scratch attach -t "$name"
}

# lxplus SSH shortcuts
alias lxp='ssh nbarnett@lxplus.cern.ch'
alias lxplus='ssh nbarnett@lxplus.cern.ch'

_lxp_ssh() {
    local cmd="$1"
    local node=""
    if [[ "$cmd" =~ ^lxp([0-9]+)$ ]]; then
        node="${BASH_REMATCH[1]:-${match[1]}}"
    elif [[ "$cmd" =~ ^lxplus([0-9]+)$ ]]; then
        node="${BASH_REMATCH[1]:-${match[1]}}"
    fi
    if [ -n "$node" ]; then
        ssh nbarnett@lxplus${node}.cern.ch
        return 0
    fi
    return 1
}

# Misc
alias path='echo $PATH | tr ":" "\n"'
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

# Shell options
export CLICOLOR=1
export LSCOLORS=GxFxCxDxBxegedabagaced
export HISTSIZE=10000
export HISTFILESIZE=20000
export HISTCONTROL=ignoredups:erasedups
if [ -z "$ZSH_VERSION" ]; then
    shopt -s histappend
    shopt -s checkwinsize
fi
