# === prompt_utils.sh ===
# General shell quality-of-life settings

if [ -z "$_ORIG_PS1" ]; then
    if [ -n "$PS1" ]; then
        _ORIG_PS1="$PS1"
    elif [ -n "$ZSH_VERSION" ]; then
        _ORIG_PS1="%m%# "
    else
        _ORIG_PS1="\u@\h \w \$ "
    fi
fi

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

# bash-only options
if [ -z "$ZSH_VERSION" ]; then
    shopt -s histappend    # append to history rather than overwriting
    shopt -s checkwinsize  # check window size after each command
fi
