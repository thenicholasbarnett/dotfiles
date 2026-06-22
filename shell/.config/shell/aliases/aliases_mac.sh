# === aliases_mac.sh ===
# Aliases for macOS
[[ "$OSTYPE" != darwin* ]] && return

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
