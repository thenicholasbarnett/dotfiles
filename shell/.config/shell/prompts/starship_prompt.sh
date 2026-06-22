# === starship_prompt.sh ===
# Cross-shell starship init — sourced on-demand via `prompt starship`

if ! command -v starship &>/dev/null; then
    echo "starship not installed — install with: curl -sS https://starship.rs/install.sh | sh"
    return 1 2>/dev/null || exit 1
fi

if [ -n "$ZSH_VERSION" ]; then
    unset TMOUT
    unset -f TRAPALRM 2>/dev/null
    precmd() { :; }
    eval "$(starship init zsh)"
else
    PROMPT_COMMAND=''
    eval "$(starship init bash)"
fi
# === end starship prompt ===
