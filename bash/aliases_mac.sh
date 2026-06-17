# === aliases_mac.sh ===
# Aliases and functions for macOS

# SSH to lxplus
# Usage: lxp 813  →  ssh nbarnett@lxplus813.cern.ch
lxp() {
    if [ -z "$1" ]; then
        echo "Usage: lxp <node number>  e.g. lxp 813"
    else
        ssh nbarnett@lxplus$1.cern.ch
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
