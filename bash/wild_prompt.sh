# === wild_prompt.sh ===
# Rotating bears, cats, and ASCII faces in color
# lxplus node shown in dark green before the face
# Change interval is itself random: linearly increasing up to 7,
# then exponentially decaying tail (rare but possible to get 20+)

_wild_state=0
_wild_count=0
_wild_exit=0
_wild_interval=5   # initial interval, will be randomized after each change

_WILD_POOL_SIZE=35

# Pick a random interval with the desired distribution:
#   - Rolls 1-100, maps to an interval
#   - 1-60  → linear range  3-7  (60% of changes)
#   - 61-80 → range         8-10 (20% of changes)
#   - 81-93 → range         11-15 (13% of changes)
#   - 94-98 → range         16-25 (5% of changes)
#   - 99-100→ range         26-40 (2% of changes — spicy)
_pick_interval() {
    local roll=$(( RANDOM % 100 + 1 ))
    if   (( roll <= 60 )); then
        _wild_interval=$(( RANDOM % 5 + 3 ))      # 3–7
    elif (( roll <= 80 )); then
        _wild_interval=$(( RANDOM % 3 + 8 ))      # 8–10
    elif (( roll <= 93 )); then
        _wild_interval=$(( RANDOM % 5 + 11 ))     # 11–15
    elif (( roll <= 98 )); then
        _wild_interval=$(( RANDOM % 10 + 16 ))    # 16–25
    else
        _wild_interval=$(( RANDOM % 15 + 26 ))    # 26–40
    fi
}

_pick_wild() {
    _wild_exit=$?
    if (( _wild_exit == 0 )); then
        _wild_count=$(( _wild_count + 1 ))
        if (( _wild_count >= _wild_interval )); then
            _wild_count=0
            local roll=$(( RANDOM % 6 + 1 ))
            if (( roll % 2 == 1 )); then           # odd = change face
                _wild_state=$(( RANDOM % _WILD_POOL_SIZE ))
            fi
            _pick_interval                         # always pick a new interval
        fi
    fi
}

# Pick a starting interval
_pick_interval

PROMPT_COMMAND='_pick_wild'

PS1='$(
    # color palette
    brown="\[\e[38;5;130m\]"
    tan="\[\e[38;5;180m\]"
    cyan="\[\e[1;36m\]"
    magenta="\[\e[1;35m\]"
    yellow="\[\e[1;33m\]"
    green="\[\e[1;32m\]"
    blue="\[\e[1;34m\]"
    pink="\[\e[38;5;213m\]"
    orange="\[\e[38;5;208m\]"
    lavender="\[\e[38;5;183m\]"
    gold="\[\e[38;5;220m\]"
    mint="\[\e[38;5;121m\]"
    coral="\[\e[38;5;209m\]"
    sky="\[\e[38;5;117m\]"
    dkgreen="\[\e[38;5;28m\]"   # dark green for lxplus node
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

    if [ $_wild_exit -eq 0 ]; then
        echo "${dkgreen}\h${reset} ${face}${reset}"
    else
        echo "${dkgreen}\h${reset} \[\e[1;31m\](×_×)${reset}"
    fi
) $ '
# === end wild prompt ===
