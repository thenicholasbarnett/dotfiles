
# vi-mode 
set -o vi

# Source global definitions
if [ -f /etc/bashrc ]; then
    . /etc/bashrc
fi

# Source aliases
for f in ~/.config/shell/aliases/*.sh; do
    [ -f "$f" ] && source "$f"
done

# Source functions
for f in ~/.config/shell/functions/*.sh; do
    [ -f "$f" ] && source "$f"
done

# Source machine-local config if present
[ -f ~/.bashrc.local ] && source ~/.bashrc.local

