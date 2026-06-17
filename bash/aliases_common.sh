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

# File inspection
alias head20='head -n 20'
alias tail20='tail -n 20'
alias logcheck='tail -n 50'
alias subhead='head -n 30'

# Safer file operations
alias cp='cp -iv'
alias mv='mv -iv'
alias rm='rm -iv'

# Prompt switching
alias bearmode='source ~/.config/bash/bear_prompt.sh'
alias wildmode='source ~/.config/bash/wild_prompt.sh'

# Misc
alias reload='source ~/.bashrc'
alias path='echo $PATH | tr ":" "\n"'
