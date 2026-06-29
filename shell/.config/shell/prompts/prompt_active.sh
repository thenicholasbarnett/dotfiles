if [ -z "$STARSHIP_CONFIG" ] && [ -f "$HOME/.config/starship/starship.toml" ]; then
    export STARSHIP_CONFIG="$HOME/.config/starship/starship.toml"
fi

if command -v starship &>/dev/null; then
    if [ -n "$ZSH_VERSION" ]; then
        eval "$(starship init zsh)"
    else
        eval "$(starship init bash)"
    fi
fi
