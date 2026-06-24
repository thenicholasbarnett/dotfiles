# === aliases_not_lxplus.sh ===
# SSH to lxplus from personal machines (mac, arch, etc.)
hostname 2>/dev/null | grep -q lxplus && return

alias lxp='ssh nbarnett@lxplus.cern.ch'
alias lxplus='ssh nbarnett@lxplus.cern.ch'

_lxp_ssh() {
    local cmd="$1" node=""
    if [[ "$cmd" =~ ^lxp([0-9]+)$ ]];     then node="${BASH_REMATCH[1]:-${match[1]}}"
    elif [[ "$cmd" =~ ^lxplus([0-9]+)$ ]]; then node="${BASH_REMATCH[1]:-${match[1]}}"
    fi
    if [ -n "$node" ]; then
        ssh nbarnett@lxplus${node}.cern.ch
        return 0
    fi
    return 1
}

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
