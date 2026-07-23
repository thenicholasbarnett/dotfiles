# === aliases_lxplus.sh ===
# Aliases and functions for lxplus / CERN environment
hostname 2>/dev/null | grep -q lxplus || return

# CMS environment
alias scrab='source /cvmfs/cms.cern.ch/crab3/crab.sh'
alias voms='voms-proxy-init --rfc --voms cms -valid 192:00'

# Grid proxy
export X509_USER_PROXY=~/tmp/x509up_u164661

# Directory shortcuts: group/work/home are functions, not plain aliases --
# `group sub/dir` cd's into a subpath and (bash only) tab-completes real
# subdirectories via _dircmd_complete below.
GROUP_DIR='/eos/cms/store/group/phys_heavyions/nbarnett'
WORK_DIR='/afs/cern.ch/work/n/nbarnett'

# clear old aliases of the same name -- an alias for "group"/"work" from a
# prior sourcing of this file (e.g. before this function-based rewrite)
# would otherwise get expanded first and break the function definitions
# below with a syntax error, since alias expansion runs before bash
# recognizes a same-named function definition
unalias group work home 2>/dev/null

_dircmd_cd() {
    local base="$1"; shift
    if [[ -n "$1" ]]; then
        cd "${base}/$1"
    else
        cd "$base"
    fi
}

group() { _dircmd_cd "$GROUP_DIR" "$@"; }
work() { _dircmd_cd "$WORK_DIR" "$@"; }
home() { _dircmd_cd "$HOME" "$@"; }

if [[ -n "$BASH_VERSION" ]]; then
    _dircmd_complete() {
        local cur base
        cur="${COMP_WORDS[COMP_CWORD]}"
        case "${COMP_WORDS[0]}" in
            group) base="$GROUP_DIR" ;;
            work) base="$WORK_DIR" ;;
            home) base="$HOME" ;;
            *) return 1 ;;
        esac
        local match matches=()
        while IFS= read -r match; do
            matches+=("${match#"${base}/"}/")
        done < <(compgen -d -- "${base}/${cur}")
        COMPREPLY=("${matches[@]}")
        compopt -o nospace 2>/dev/null
    }
    complete -F _dircmd_complete group work home
fi

# _CNF_GUARD stops a helper that itself isn't defined (e.g. a minimal
# non-interactive shell) from re-entering this handler forever
_lxplus_command_not_found() {
    local shell_name="$1"; shift
    local cmd="$1"; shift
    if [ -n "$_CNF_GUARD" ]; then
        echo "$shell_name: $cmd: command not found" >&2
        return 127
    fi
    local _CNF_GUARD=1
    # head/tail by number
    type _ht_cmd &>/dev/null && _ht_cmd "$cmd" "$@" 2>/dev/null && return 0
    # lxp node ssh
    type _lxp_ssh &>/dev/null && _lxp_ssh "$cmd" && return 0
    echo "$shell_name: $cmd: command not found" >&2
    return 127
}

# bash
command_not_found_handle() {
    _lxplus_command_not_found bash "$@"
}

# zsh
command_not_found_handler() {
    _lxplus_command_not_found zsh "$@"
}

# Print current lxplus node name (e.g. lxplus813)
alias 'lxq'='hostname'

# Condor / CRAB
alias cq='condor_q'
alias cs='crab status'
alias crm='condor_rm'
alias crma='condor_rm -all'
