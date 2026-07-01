# === aliases_not_lxplus.sh ===
# Non-lxplus command-not-found shortcuts
hostname 2>/dev/null | grep -q lxplus && return

# bash
command_not_found_handle() {
    _ht_cmd "$@" && return 0
    _kk_cmd "$@" && return 0
    type _kitty_copy_cmd &>/dev/null && _kitty_copy_cmd "$@" && return 0
    _lxp_ssh "$1" && return 0
    echo "bash: $1: command not found"
    return 127
}

# zsh
command_not_found_handler() {
    _ht_cmd "$@" && return 0
    _kk_cmd "$@" && return 0
    type _kitty_copy_cmd &>/dev/null && _kitty_copy_cmd "$@" && return 0
    _lxp_ssh "$1" && return 0
    echo "zsh: $1: command not found"
    return 127
}
