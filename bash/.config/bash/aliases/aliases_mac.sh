# === aliases_mac.sh ===
# Aliases and functions for macOS
[[ "$OSTYPE" != darwin* ]] && return

# SSH to lxplus nodes — no space, number attached directly
# Usage: lxp813    →  ssh nbarnett@lxplus813.cern.ch
#        lxplus813 →  same thing
# Plain lxp or lxplus → ssh nbarnett@lxplus.cern.ch
alias lxp='ssh nbarnett@lxplus.cern.ch'
alias lxplus='ssh nbarnett@lxplus.cern.ch'

_lxp_ssh() {
    local cmd="$1" node=""
    if [[ "$cmd" =~ ^lxp([0-9]+)$ ]];     then node="${BASH_REMATCH[1]}"
    elif [[ "$cmd" =~ ^lxplus([0-9]+)$ ]]; then node="${BASH_REMATCH[1]}"
    fi
    if [ -n "$node" ]; then
        ssh nbarnett@lxplus${node}.cern.ch
        return 0
    fi
    return 1
}

# bash
command_not_found_handle() {
    _ht_cmd "$@" && return 0
    _lxp_ssh "$1" && return 0
    echo "bash: $1: command not found"
    return 127
}

# zsh
command_not_found_handler() {
    _ht_cmd "$@" && return 0
    _lxp_ssh "$1" && return 0
    echo "zsh: $1: command not found"
    return 127
}

# Open VS Code from terminal
alias code='open -a "Visual Studio Code"'

# Finder
alias showfiles='defaults write com.apple.finder AppleShowAllFiles YES && killall Finder'
alias hidefiles='defaults write com.apple.finder AppleShowAllFiles NO && killall Finder'

# macOS clipboard
alias pbp='pbpaste'
alias pbc='pbcopy'

# Homebrew
alias brewup='brew update && brew upgrade && brew cleanup'
