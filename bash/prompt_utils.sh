# === prompt_utils.sh ===
# General shell quality-of-life settings

# Show git branch in prompt-ready variable
parse_git_branch() {
    git branch 2>/dev/null | grep '*' | sed 's/* //'
}

# Colored ls by default
export CLICOLOR=1
export LSCOLORS=GxFxCxDxBxegedabagaced

# Larger history — never lose a command
export HISTSIZE=10000
export HISTFILESIZE=20000
export HISTCONTROL=ignoredups:erasedups

# Append to history rather than overwriting
shopt -s histappend

# Check window size after each command
shopt -s checkwinsize
