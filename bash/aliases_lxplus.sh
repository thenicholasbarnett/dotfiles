# === aliases_lxplus.sh ===
# Aliases and functions for lxplus / CERN environment

# CMS environment
alias cms='source /cvmfs/cms.cern.ch/cmsset_default.sh'
alias crab='source /cvmfs/cms.cern.ch/crab3/crab.sh'
alias voms='voms-proxy-init --voms cms'

# EOS navigation
alias myeos='cd /eos/cms/store/group/phys_heavyions/nbarnett'
alias eosmount='eos root://eoscms.cern.ch'

# SSH to specific lxplus nodes by number
# Usage: lxp 813  →  ssh lxplus813
lxp() {
    if [ -z "$1" ]; then
        echo "Usage: lxp <node number>  e.g. lxp 813"
    else
        ssh lxplus$1
    fi
}

# Print current lxplus node name (e.g. lxplus813)
alias lxp?='hostname'

# Condor
alias condorq='condor_q'
alias condorstat='condor_status'
alias condorlog='tail -n 50 logs/job_001.log'

# Quick directory shortcuts
alias cmswork='cd ~/public/HiForest'
