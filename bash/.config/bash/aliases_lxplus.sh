# === aliases_lxplus.sh ===
# Aliases and functions for lxplus / CERN environment

# CMS environment
alias cms='source /cvmfs/cms.cern.ch/cmsset_default.sh'
alias crab='source /cvmfs/cms.cern.ch/crab3/crab.sh'
alias voms='voms-proxy-init --voms cms'

# EOS navigation
alias myeos='cd /eos/cms/store/group/phys_heavyions/nbarnett'
alias eosmount='eos root://eoscms.cern.ch'

# SSH to lxplus nodes — no space, number attached directly
# Usage: lxp813    →  ssh lxplus813
#        lxplus813 →  same thing
# Automatically uses short form on lxplus, full CERN address from mac
command_not_found_handle() {
    local cmd="$1"
    local node=""

    if [[ "$cmd" =~ ^lxp([0-9]+)$ ]]; then
        node="${BASH_REMATCH[1]}"
    elif [[ "$cmd" =~ ^lxplus([0-9]+)$ ]]; then
        node="${BASH_REMATCH[1]}"
    fi

    if [ -n "$node" ]; then
        if hostname | grep -q "lxplus"; then
            ssh lxplus${node}
        else
            ssh nbarnett@lxplus${node}.cern.ch
        fi
    else
        echo "bash: $cmd: command not found"
        return 127
    fi
}

# Print current lxplus node name (e.g. lxplus813)
alias 'lxp?'='hostname'

# Condor
alias condorq='condor_q'
alias condorstat='condor_status'
alias condorlog='tail -n 50 logs/job_001.log'

# Quick directory shortcuts
alias cmswork='cd ~/public/HiForest'
