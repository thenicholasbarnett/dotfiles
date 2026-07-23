# === aliases_not_lxplus.sh ===
# Non-lxplus command-not-found shortcuts
hostname 2>/dev/null | grep -q lxplus && return

# Emacs — always terminal UI, and reuse a lazily-started daemon instead of
# a fresh process each time. -a "" auto-starts the daemon on first call.
alias emacs='emacsclient -nw -a ""'

# bash — _CNF_GUARD stops a helper that itself isn't defined (e.g. a
# minimal non-interactive shell) from re-entering this handler forever
command_not_found_handle() {
    if [ -n "$_CNF_GUARD" ]; then
        echo "bash: $1: command not found"
        return 127
    fi
    local _CNF_GUARD=1
    type _ht_cmd &>/dev/null && _ht_cmd "$@" && return 0
    type _kitty_copy_cmd &>/dev/null && _kitty_copy_cmd "$@" && return 0
    type _lxp_ssh &>/dev/null && _lxp_ssh "$1" && return 0
    echo "bash: $1: command not found"
    return 127
}

# zsh
command_not_found_handler() {
    if [ -n "$_CNF_GUARD" ]; then
        echo "zsh: $1: command not found"
        return 127
    fi
    local _CNF_GUARD=1
    type _ht_cmd &>/dev/null && _ht_cmd "$@" && return 0
    type _kitty_copy_cmd &>/dev/null && _kitty_copy_cmd "$@" && return 0
    type _lxp_ssh &>/dev/null && _lxp_ssh "$1" && return 0
    echo "zsh: $1: command not found"
    return 127
}
