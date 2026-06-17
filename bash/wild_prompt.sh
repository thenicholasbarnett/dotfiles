# === wild_prompt.sh ===
# Rotating bears, cats, and ASCII faces in color
# Works on both bash and zsh
# Face flanks current directory, flips left 25% of the time
# Change interval is random: linear up to 7, exponential decay tail

_wild_state=0
_wild_count=0
_wild_exit=0
_wild_interval=5
_wild_face_left=0

_WILD_POOL_SIZE=35

_pick_interval() {
    local roll=$(( RANDOM % 100 + 1 ))
    if   (( roll <= 60 )); then _wild_interval=$(( RANDOM % 5 + 3  ))
    elif (( roll <= 80 )); then _wild_interval=$(( RANDOM % 3 + 8  ))
    elif (( roll <= 93 )); then _wild_interval=$(( RANDOM % 5 + 11 ))
    elif (( roll <= 98 )); then _wild_interval=$(( RANDOM % 10 + 16))
    else                        _wild_interval=$(( RANDOM % 15 + 26))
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
            local pos=$(( RANDOM % 4 ))
            _wild_face_left=$(( pos == 0 ? 1 : 0 ))
            _pick_interval
        fi
    fi
}

_pick_interval

# Returns the face string with color — shared by bash and zsh paths
_wild_get_face() {
    local brown="\e[38;5;130m"   tan="\e[38;5;180m"
    local cyan="\e[1;36m"        magenta="\e[1;35m"
    local yellow="\e[1;33m"      green="\e[1;32m"
    local pink="\e[38;5;213m"    orange="\e[38;5;208m"
    local lavender="\e[38;5;183m" gold="\e[38;5;220m"
    local mint="\e[38;5;121m"    coral="\e[38;5;209m"
    local sky="\e[38;5;117m"     reset="\e[0m"

    local face
    case $_wild_state in
        0)  face="${brown}ʕ•ᴥ•ʔ${reset}"                                  ;;
        1)  face="${cyan}ʕ◉ᴥ◉ʔ${reset}"                                   ;;
        2)  face="${lavender}ʕ-ᴥ-ʔ${reset}"                               ;;
        3)  face="${mint}ʕ°ᴥ°ʔ${reset}"                                   ;;
        4)  face="${orange}ʕ⊙ᴥ⊙ʔ${reset}"                                ;;
        5)  face="${gold}ʕ≧ᴥ≦ʔ${reset}"                                   ;;
        6)  face="${pink}ʕ￫ᴥ￩ʔ${reset}"                                   ;;
        7)  face="${tan}ʕ·ᴥ·ʔ${reset}"                                    ;;
        8)  face="${coral}ʕ^ᴥ^ʔ${reset}"                                  ;;
        9)  face="${magenta}=(${yellow}^.^${magenta})=${reset}"            ;;
        10) face="${cyan}=(${pink}^ω^${cyan})=${reset}"                    ;;
        11) face="${green}=(^-^)=${reset}"                                  ;;
        12) face="${lavender}=(=${pink}^.^${lavender}=)${reset}"           ;;
        13) face="${orange}=(^o^)=${reset}"                                 ;;
        14) face="${gold}=(${cyan}^_^${gold})=${reset}"                    ;;
        15) face="${coral}=(^•ω•^)${reset}"                                ;;
        16) face="${green}(•‿•)${reset}"                                    ;;
        17) face="${brown}(ᵔᴥᵔ)${reset}"                                   ;;
        18) face="${magenta}(¬‿¬)${reset}"                                  ;;
        19) face="${cyan}(◕‿◕)${reset}"                                     ;;
        20) face="${gold}(≧▽≦)${reset}"                                     ;;
        21) face="${lavender}(￣▽￣)${reset}"                               ;;
        22) face="${pink}(^▽^)${reset}"                                     ;;
        23) face="${orange}(ᵒ̷ᴥᵒ̷)${reset}"                                ;;
        24) face="${mint}(•ᴗ•)${reset}"                                     ;;
        25) face="${gold}(☆${cyan}▽${gold}☆)${reset}"                      ;;
        26) face="${sky}(⌒‿⌒)${reset}"                                     ;;
        27) face="${pink}(｡${magenta}◕‿◕${pink}｡)${reset}"                ;;
        28) face="${green}(✿${yellow}◠‿◠${green})${reset}"                 ;;
        29) face="${cyan}(^ω^)${reset}"                                     ;;
        30) face="${coral}(o^▽^o)${reset}"                                  ;;
        31) face="${yellow}(ﾉ${orange}◕ヮ◕${yellow})ﾉ${reset}"             ;;
        32) face="${mint}( ͡°${sky} ͜ʖ${mint} ͡°)${reset}"                ;;
        33) face="${gold}(ง${orange}ツ${gold})ว${reset}"                    ;;
        34) face="${lavender}(ʘ‿ʘ)${reset}"                                ;;
        *)  face="${brown}ʕ•ᴥ•ʔ${reset}"                                   ;;
    esac
    printf "%s" "$face"
}

# ── bash path ──────────────────────────────────────────────────────────────
if [ -z "$ZSH_VERSION" ]; then
    PROMPT_COMMAND='_pick_wild'

    _wild_prompt_bash() {
        local dkgreen="\e[38;5;28m" reset="\e[0m" red="\e[1;31m"
        local face loc
        if [ $_wild_exit -eq 0 ]; then
            face="$(_wild_get_face)"
            loc="\[${dkgreen}\]\W\[${reset}\]"
            if [ $_wild_face_left -eq 1 ]; then
                printf "\[%s\] \[%s\]" "$face" "$loc"
            else
                printf "%s %s" "$loc" "\[${face}\]"
            fi
        else
            printf "\[${red}\](×_×)\[${reset}\]"
        fi
    }

    PS1='$(_wild_prompt_bash) $ '

# ── zsh path ───────────────────────────────────────────────────────────────
else
    setopt PROMPT_SUBST
    precmd() { _pick_wild; }

    _wild_prompt_zsh() {
        local dkgreen="%F{28}" reset="%f" red="%F{red}"
        local face loc
        if [ $_wild_exit -eq 0 ]; then
            face="$(_wild_get_face)"
            loc="${dkgreen}%1~${reset}"
            if [ $_wild_face_left -eq 1 ]; then
                printf "%s %s" "$face" "$loc"
            else
                printf "%s %s" "$loc" "$face"
            fi
        else
            printf "%s(×_×)%s" "$red" "$reset"
        fi
    }

    PS1='$(_wild_prompt_zsh) $ '
fi
# === end wild prompt ===
