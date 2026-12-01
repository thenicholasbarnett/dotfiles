# .bashrc

# Source global definitions
if [ -f /etc/bashrc ]; then
    . /etc/bashrc
fi

# User-local binaries (claude, nerd-font tools, etc.) — same as zsh/.zshrc
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin:$PATH" ;;
esac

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
