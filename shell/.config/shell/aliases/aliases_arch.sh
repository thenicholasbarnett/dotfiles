# === aliases_arch.sh ===
# Aliases for Arch Linux
[ ! -f /etc/arch-release ] && return

k() {
    local text
    if [ -n "$_KN_TEXT" ]; then
        text="$_KN_TEXT"
        unset _KN_TEXT
    else
        text=$(kitty @ get-text --extent=screen)
    fi
    if [ $# -le 1 ]; then
        printf '%s\n' "$text" | tail -n "${1:-10}" | wl-copy
    else
        local hi=$1 lo=$2
        if [ "$lo" -gt "$hi" ]; then local tmp=$hi; hi=$lo; lo=$tmp; fi
        printf '%s\n' "$text" | tail -n "$hi" | head -n $((hi - lo + 1)) | wl-copy
    fi
}

kn() {
    local n="${1:-20}" count tmp
    _KN_TEXT=$(kitty @ get-text --extent=screen)
    local text
    text=$(printf '%s\n' "$_KN_TEXT" | tail -n "$n")
    count=$(printf '%s\n' "$text" | wc -l)
    tmp=$(mktemp)
    printf '%s\n' "$text" | awk -v c="$count" '{printf "%3d  %s\n", c - NR + 1, $0}' > "$tmp"
    kitty @ launch --type=overlay bash -c "less '$tmp'; rm -f '$tmp'" > /dev/null
}

_kitty_copy_cmd() {
    local cmd="$1"
    if [[ "$cmd" =~ ^k([0-9]+)$ ]]; then
        local n="${BASH_REMATCH[1]:-${match[1]}}"
        local text
        if [ -n "$_KN_TEXT" ]; then
            text="$_KN_TEXT"
            unset _KN_TEXT
        else
            text=$(kitty @ get-text --extent=screen)
        fi
        printf '%s\n' "$text" | tail -n "$n" | wl-copy
        return 0
    fi
    return 1
}
