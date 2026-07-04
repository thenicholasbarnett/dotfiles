# === aliases_lxplus.sh ===
# Aliases and functions for lxplus / CERN environment
hostname 2>/dev/null | grep -q lxplus || return

# CMS environment
alias scrab='source /cvmfs/cms.cern.ch/crab3/crab.sh'
alias voms='voms-proxy-init --rfc --voms cms -valid 192:00'

# Grid proxy
export X509_USER_PROXY=~/tmp/x509up_u164661

# Directory shortcuts
alias work='cd /afs/cern.ch/work/n/nbarnett'
alias group='cd /eos/cms/store/group/phys_heavyions/nbarnett'

_lxplus_command_not_found() {
    local shell_name="$1"; shift
    local cmd="$1"; shift
    # head/tail by number
    _ht_cmd "$cmd" "$@" 2>/dev/null && return 0
    # lxp node ssh
    _lxp_ssh "$cmd" && return 0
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
