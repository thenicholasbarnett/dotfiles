# === wild_prompt.sh ===
# Rotating bears, cats, and ASCII faces in color
# - On lxplus: shows node name (dark green), e.g. lxplus813
# - On mac:    shows current directory (dark green), e.g. ~/CMS
# - 75% of the time: face is on the RIGHT  →  lxplus813 ʕ•ᴥ•ʔ $
# - 25% of the time: face is on the LEFT   →  ʕ•ᴥ•ʔ lxplus813 $
# Change interval is itself random: linear up to 7, exponential decay tail

_wild_state=0
_wild_count=0
_wild_exit=0
_wild_interval=5
_wild_face_left=0   # 0 = face right (default), 1 = face left

_WILD_POOL_SIZE=35

_pick_interval() {
    local roll=$(( RANDOM % 100 + 1 ))
    if   (( roll <= 60 )); then
        _wild_interval=$(( RANDOM % 5 + 3 ))      # 3–7   (60%)
    elif (( roll <= 80 )); then
        _wild_interval=$(( RANDOM % 3 + 8 ))      # 8–10  (20%)
    elif (( roll <= 93 )); then
        _wild_interval=$(( RANDOM % 5 + 11 ))     # 11–15 (13%)
    elif (( roll <= 98 )); then
        _wild_interval=$(( RANDOM % 10 + 16 ))    # 16–25 (5%)
    else
        _wild_interval=$(( RANDOM % 15 + 26 ))    # 26–40 (2%)
    fi
}

_pick_wild() {
    _wild_exit=$?
    if (( _wild_exit == 0 )); then
        _wild_count=$(( _wild_count + 1 ))
        if (( _wild_count >= _wild_interval )); then
            _wild_count=0
            local roll=$(( RANDOM % 6 + 1 ))
            if (( roll % 2 == 1 )); then
                _wild_state=$(( RANDOM % _WILD_POOL_SIZE ))
            fi
            # 25% chance face flips to the left
            local pos=$(( RANDOM % 4 ))
            if (( pos == 0 )); then
                _wild_face_left=1
            else
                _wild_face_left=0
            fi
            _pick_interval
        fi
    fi
}

_pick_interval
PROMPT_COMMAND='_pick_wild'

PS1='$(
    brown="\[\e[38;5;130m\]"
    tan="\[\e[38;5;180m\]"
    cyan="\[\e[1;36m\]"
    magenta="\[\e[1;35m\]"
    yellow="\[\e[1;33m\]"
    green="\[\e[1;32m\]"
    pink="\[\e[38;5;213m\]"
    orange="\[\e[38;5;208m\]"
    lavender="\[\e[38;5;183m\]"
    gold="\[\e[38;5;220m\]"
    mint="\[\e[38;5;121m\]"
    coral="\[\e[38;5;209m\]"
    sky="\[\e[38;5;117m\]"
    dkgreen="\[\e[38;5;28m\]"
    reset="\[\e[0m\]"

    case $_wild_state in
        # --- Bears ---
        0)  face="${brown}ʕ•ᴥ•ʔ"                                      ;;
        1)  face="${cyan}ʕ◉ᴥ◉ʔ"                                       ;;
        2)  face="${lavender}ʕ-ᴥ-ʔ"                                    ;;
        3)  face="${mint}ʕ°ᴥ°ʔ"                                        ;;
        4)  face="${orange}ʕ⊙ᴥ⊙ʔ"                                     ;;
        5)  face="${gold}ʕ≧ᴥ≦ʔ"                                        ;;
        6)  face="${pink}ʕ￫ᴥ￩ʔ"                                        ;;
        7)  face="${tan}ʕ·ᴥ·ʔ"                                         ;;
        8)  face="${coral}ʕ^ᴥ^ʔ"                                       ;;
        # --- Cats ---
        9)  face="${magenta}=(${yellow}^.^${magenta})="                 ;;
        10) face="${cyan}=(${pink}^ω^${cyan})="                         ;;
        11) face="${green}=(^-^)="                                       ;;
        12) face="${lavender}=(=${pink}^.^${lavender}=)"                ;;
        13) face="${orange}=(^o^)="                                      ;;
        14) face="${gold}=(${cyan}^_^${gold})="                         ;;
        15) face="${coral}=(^•ω•^)"                                      ;;
        # --- ASCII faces ---
        16) face="${green}(•‿•)"                                         ;;
        17) face="${brown}(ᵔᴥᵔ)"                                        ;;
        18) face="${magenta}(¬‿¬)"                                       ;;
        19) face="${cyan}(◕‿◕)"                                          ;;
        20) face="${gold}(≧▽≦)"                                          ;;
        21) face="${lavender}(￣▽￣)"                                     ;;
        22) face="${pink}(^▽^)"                                          ;;
        23) face="${orange}(ᵒ̷ᴥᵒ̷)"                                      ;;
        24) face="${mint}(•ᴗ•)"                                          ;;
        25) face="${gold}(☆${cyan}▽${gold}☆)"                           ;;
        26) face="${sky}(⌒‿⌒)"                                          ;;
        27) face="${pink}(｡${magenta}◕‿◕${pink}｡)"                     ;;
        28) face="${green}(✿${yellow}◠‿◠${green})"                      ;;
        29) face="${cyan}(^ω^)"                                          ;;
        30) face="${coral}(o^▽^o)"                                       ;;
        31) face="${yellow}(ﾉ${orange}◕ヮ◕${yellow})ﾉ"                  ;;
        32) face="${mint}( ͡°${sky} ͜ʖ${mint} ͡°)"                      ;;
        33) face="${gold}(ง${orange}ツ${gold})ว"                         ;;
        34) face="${lavender}(ʘ‿ʘ)"                                      ;;
        *)  face="${brown}ʕ•ᴥ•ʔ"                                        ;;
    esac

    # Detect machine: lxplus shows node, mac shows current dir
    if hostname | grep -q "lxplus"; then
        location="${dkgreen}\h${reset}"
    else
        location="${dkgreen}\W${reset}"
    fi

    # Success vs failure
    if [ $_wild_exit -eq 0 ]; then
        active_face="${face}${reset}"
    else
        active_face="\[\e[1;31m\](×_×)${reset}"
    fi

    # 25% chance face is on the left of location
    if [ $_wild_face_left -eq 1 ]; then
        echo "${active_face} ${location}"
    else
        echo "${location} ${active_face}"
    fi
) $ '
# === end wild prompt ===
