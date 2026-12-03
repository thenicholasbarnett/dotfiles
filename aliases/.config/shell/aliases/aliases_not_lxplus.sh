# === aliases_not_lxplus.sh ===
# Non-lxplus command-not-found shortcuts
hostname 2>/dev/null | grep -q lxplus && return

# Helpers are checked with typeset -f first: a shell that copied the handler
# but not the helpers (e.g. Claude Code's shell snapshots) would otherwise
# hit the handler again for each missing helper and fork forever.

# bash
command_not_found_handle() {
    typeset -f _ht_cmd >/dev/null && _ht_cmd "$@" && return 0
    typeset -f _kitty_copy_cmd >/dev/null && _kitty_copy_cmd "$@" && return 0
    typeset -f _lxp_ssh >/dev/null && _lxp_ssh "$1" && return 0
    echo "bash: $1: command not found"
    return 127
}

# zsh
command_not_found_handler() {
    typeset -f _ht_cmd >/dev/null && _ht_cmd "$@" && return 0
    typeset -f _kitty_copy_cmd >/dev/null && _kitty_copy_cmd "$@" && return 0
    typeset -f _lxp_ssh >/dev/null && _lxp_ssh "$1" && return 0
    echo "zsh: $1: command not found"
    return 127
}
