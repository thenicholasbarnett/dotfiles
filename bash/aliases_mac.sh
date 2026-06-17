# === aliases_mac.sh ===
# Aliases and functions for macOS

# SSH to lxplus nodes — no space, number attached directly
# Usage: lxp813    →  ssh nbarnett@lxplus813.cern.ch
#        lxplus813 →  same thing
command_not_found_handle() {
    local cmd="$1"
    local node=""

    if [[ "$cmd" =~ ^lxp([0-9]+)$ ]]; then
        node="${BASH_REMATCH[1]}"
    elif [[ "$cmd" =~ ^lxplus([0-9]+)$ ]]; then
        node="${BASH_REMATCH[1]}"
    fi

    if [ -n "$node" ]; then
        ssh nbarnett@lxplus${node}.cern.ch
    else
        echo "bash: $cmd: command not found"
        return 127
    fi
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
