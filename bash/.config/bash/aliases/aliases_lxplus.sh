# === aliases_lxplus.sh ===
# Aliases and functions for lxplus / CERN environment

# CMS environment
alias cms='source /cvmfs/cms.cern.ch/cmsset_default.sh'
alias crab='source /cvmfs/cms.cern.ch/crab3/crab.sh'
alias voms='voms-proxy-init --rfc --voms cms -valid 192:00'

# Grid proxy
export X509_USER_PROXY=~/tmp/x509up_u164661

# Directory shortcuts
alias work='cd /afs/cern.ch/work/n/nbarnett'
alias group='cd /eos/cms/store/group/phys_heavyions/nbarnett'
alias myeos='cd /eos/cms/store/group/phys_heavyions/nbarnett'
alias eosmount='eos root://eoscms.cern.ch'

# Tmux
alias tt='tmux new-session -A -D -s'   # tt mysession — attach or create
alias td='tmux kill-session -t'         # td mysession — kill session
alias ts='tmux ls'                      # list sessions

# SSH to lxplus nodes — no space, number attached directly
# Usage: lxp813    →  ssh lxplus813
#        lxplus813 →  same thing
command_not_found_handle() {
    local cmd="$1"; shift
    # head/tail by number
    _ht_cmd "$cmd" "$@" 2>/dev/null && return 0
    # lxp node ssh
    local node=""
    if [[ "$cmd" =~ ^lxp([0-9]+)$ ]];    then node="${BASH_REMATCH[1]}"
    elif [[ "$cmd" =~ ^lxplus([0-9]+)$ ]]; then node="${BASH_REMATCH[1]}"
    fi
    if [ -n "$node" ]; then
        ssh lxplus${node}
        return 0
    fi
    echo "bash: $cmd: command not found" >&2
    return 127
}

# Print current lxplus node name (e.g. lxplus813)
alias 'lxp?'='hostname'

# Condor
alias condorq='condor_q'
alias condorstat='condor_status'
alias condorlog='tail -n 50 logs/job_001.log'
