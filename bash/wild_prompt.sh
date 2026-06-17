# === wild_prompt.sh ===
# Three independent random rolls each interval:
#   1. which face
#   2. which color scheme (some single, some multicolor)
#   3. which side of the directory (left 25%, right 75%)

_wild_state=0
_wild_color=0
_wild_face_left=0
_wild_count=0
_wild_exit=0
_wild_interval=5

_WILD_POOL_SIZE=35
_WILD_COLOR_POOL=20   # number of color schemes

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
            # Three independent rolls
            local froll=$(( RANDOM % 6 + 1 ))
            if (( froll % 2 == 1 )); then
                _wild_state=$(( RANDOM % _WILD_POOL_SIZE ))
            fi
            _wild_color=$(( RANDOM % _WILD_COLOR_POOL ))
            _wild_face_left=$(( (RANDOM % 4) == 0 ? 1 : 0 ))
            _pick_interval
        fi
    fi
}

_pick_interval

_wild_get_face() {
    case $_wild_state in
        0)  echo "ʕ•ᴥ•ʔ"     ;; 1)  echo "ʕ◉ᴥ◉ʔ"    ;;
        2)  echo "ʕ-ᴥ-ʔ"     ;; 3)  echo "ʕ°ᴥ°ʔ"    ;;
        4)  echo "ʕ⊙ᴥ⊙ʔ"    ;; 5)  echo "ʕ≧ᴥ≦ʔ"    ;;
        6)  echo "ʕ￫ᴥ￩ʔ"    ;; 7)  echo "ʕ·ᴥ·ʔ"    ;;
        8)  echo "ʕ^ᴥ^ʔ"     ;; 9)  echo "=(^.^)="   ;;
        10) echo "=(^ω^)="    ;; 11) echo "=(^-^)="   ;;
        12) echo "=(=^.^=)"   ;; 13) echo "=(^o^)="   ;;
        14) echo "=(^_^)="    ;; 15) echo "=(^•ω•^)"  ;;
        16) echo "(•‿•)"      ;; 17) echo "(ᵔᴥᵔ)"     ;;
        18) echo "(¬‿¬)"      ;; 19) echo "(◕‿◕)"     ;;
        20) echo "(≧▽≦)"      ;; 21) echo "(￣▽￣)"    ;;
        22) echo "(^▽^)"      ;; 23) echo "(ᵒ̷ᴥᵒ̷)"    ;;
        24) echo "(•ᴗ•)"      ;; 25) echo "(☆▽☆)"     ;;
        26) echo "(⌒‿⌒)"     ;; 27) echo "(｡◕‿◕｡)"   ;;
        28) echo "(✿◠‿◠)"    ;; 29) echo "(^ω^)"      ;;
        30) echo "(o^▽^o)"    ;; 31) echo "(ﾉ◕ヮ◕)ﾉ"  ;;
        32) echo "( ͡° ͜ʖ ͡°)" ;; 33) echo "(งツ)ว"    ;;
        34) echo "(ʘ‿ʘ)"      ;; *)  echo "ʕ•ᴥ•ʔ"    ;;
    esac
}

if [ -n "$ZSH_VERSION" ]; then
    setopt PROMPT_SUBST

    precmd() {
        _pick_wild
        local face=$(_wild_get_face)
        local loc="%F{28}%1~%f"
        local colored_face

        if [ $_wild_exit -ne 0 ]; then
            PS1="%F{196}(×_×)%f $ "
            return
        fi

        # 20 color schemes — some single, some multicolor
        # For multicolor we split the face into parts
        # Parts: [outer] [inner] where inner = middle char(s)
        # We use zsh prompt expansion directly here
        case $_wild_color in
            0)  colored_face="%F{130}${face}%f"                        ;;  # brown
            1)  colored_face="%F{51}${face}%f"                         ;;  # cyan
            2)  colored_face="%F{183}${face}%f"                        ;;  # lavender
            3)  colored_face="%F{121}${face}%f"                        ;;  # mint
            4)  colored_face="%F{208}${face}%f"                        ;;  # orange
            5)  colored_face="%F{220}${face}%f"                        ;;  # gold
            6)  colored_face="%F{213}${face}%f"                        ;;  # pink
            7)  colored_face="%F{209}${face}%f"                        ;;  # coral
            8)  colored_face="%F{117}${face}%f"                        ;;  # sky blue
            9)  colored_face="%F{46}${face}%f"                         ;;  # bright green
            # multicolor from here — wrap first char, middle, last char
            10) colored_face="%F{213}${face[1,2]}%F{220}${face[3,-3]}%F{213}${face[-2,-1]}%f"  ;;  # pink/gold/pink
            11) colored_face="%F{51}${face[1,2]}%F{201}${face[3,-3]}%F{51}${face[-2,-1]}%f"   ;;  # cyan/magenta/cyan
            12) colored_face="%F{220}${face[1,2]}%F{208}${face[3,-3]}%F{220}${face[-2,-1]}%f" ;;  # gold/orange/gold
            13) colored_face="%F{121}${face[1,2]}%F{46}${face[3,-3]}%F{121}${face[-2,-1]}%f"  ;;  # mint/green/mint
            14) colored_face="%F{183}${face[1,2]}%F{213}${face[3,-3]}%F{183}${face[-2,-1]}%f" ;;  # lavender/pink/lavender
            15) colored_face="%F{117}${face[1,2]}%F{51}${face[3,-3]}%F{117}${face[-2,-1]}%f"  ;;  # sky/cyan/sky
            16) colored_face="%F{209}${face[1,2]}%F{220}${face[3,-3]}%F{209}${face[-2,-1]}%f" ;;  # coral/gold/coral
            17) colored_face="%F{201}${face[1,2]}%F{130}${face[3,-3]}%F{201}${face[-2,-1]}%f" ;;  # magenta/brown/magenta
            18) colored_face="%F{226}${face[1,2]}%F{208}${face[3,-3]}%F{226}${face[-2,-1]}%f" ;;  # yellow/orange/yellow
            19) colored_face="%F{46}${face[1,2]}%F{220}${face[3,-3]}%F{46}${face[-2,-1]}%f"   ;;  # green/gold/green
            *)  colored_face="%F{130}${face}%f"                        ;;
        esac

        if [ $_wild_face_left -eq 1 ]; then
            PS1="${colored_face} ${loc} $ "
        else
            PS1="${loc} ${colored_face} $ "
        fi
    }

else
    # ── bash ─────────────────────────────────────────────────────────────
    PROMPT_COMMAND='_pick_wild'

    _wild_prompt_bash() {
        local face=$(_wild_get_face)
        local loc="\[\e[38;5;28m\]\W\[\e[0m\]"
        local r="\[\e[0m\]"
        local colored_face

        if [ $_wild_exit -ne 0 ]; then
            printf "\[\e[1;31m\](×_×)\[\e[0m\]"
            return
        fi

        local c1 c2
        case $_wild_color in
            0)  c1="130"; colored_face="\[\e[38;5;${c1}m\]${face}${r}" ;;
            1)  c1="51";  colored_face="\[\e[38;5;${c1}m\]${face}${r}" ;;
            2)  c1="183"; colored_face="\[\e[38;5;${c1}m\]${face}${r}" ;;
            3)  c1="121"; colored_face="\[\e[38;5;${c1}m\]${face}${r}" ;;
            4)  c1="208"; colored_face="\[\e[38;5;${c1}m\]${face}${r}" ;;
            5)  c1="220"; colored_face="\[\e[38;5;${c1}m\]${face}${r}" ;;
            6)  c1="213"; colored_face="\[\e[38;5;${c1}m\]${face}${r}" ;;
            7)  c1="209"; colored_face="\[\e[38;5;${c1}m\]${face}${r}" ;;
            8)  c1="117"; colored_face="\[\e[38;5;${c1}m\]${face}${r}" ;;
            9)  c1="46";  colored_face="\[\e[38;5;${c1}m\]${face}${r}" ;;
            10) colored_face="\[\e[38;5;213m\]${face:0:2}\[\e[38;5;220m\]${face:2:-2}\[\e[38;5;213m\]${face: -2}${r}" ;;
            11) colored_face="\[\e[38;5;51m\]${face:0:2}\[\e[38;5;201m\]${face:2:-2}\[\e[38;5;51m\]${face: -2}${r}"  ;;
            12) colored_face="\[\e[38;5;220m\]${face:0:2}\[\e[38;5;208m\]${face:2:-2}\[\e[38;5;220m\]${face: -2}${r}" ;;
            13) colored_face="\[\e[38;5;121m\]${face:0:2}\[\e[38;5;46m\]${face:2:-2}\[\e[38;5;121m\]${face: -2}${r}"  ;;
            14) colored_face="\[\e[38;5;183m\]${face:0:2}\[\e[38;5;213m\]${face:2:-2}\[\e[38;5;183m\]${face: -2}${r}" ;;
            15) colored_face="\[\e[38;5;117m\]${face:0:2}\[\e[38;5;51m\]${face:2:-2}\[\e[38;5;117m\]${face: -2}${r}"  ;;
            16) colored_face="\[\e[38;5;209m\]${face:0:2}\[\e[38;5;220m\]${face:2:-2}\[\e[38;5;209m\]${face: -2}${r}" ;;
            17) colored_face="\[\e[38;5;201m\]${face:0:2}\[\e[38;5;130m\]${face:2:-2}\[\e[38;5;201m\]${face: -2}${r}" ;;
            18) colored_face="\[\e[38;5;226m\]${face:0:2}\[\e[38;5;208m\]${face:2:-2}\[\e[38;5;226m\]${face: -2}${r}" ;;
            19) colored_face="\[\e[38;5;46m\]${face:0:2}\[\e[38;5;220m\]${face:2:-2}\[\e[38;5;46m\]${face: -2}${r}"   ;;
            *)  colored_face="\[\e[38;5;130m\]${face}${r}" ;;
        esac

        if [ $_wild_face_left -eq 1 ]; then
            printf "%s %s" "$colored_face" "$loc"
        else
            printf "%s %s" "$loc" "$colored_face"
        fi
    }

    PS1='$(_wild_prompt_bash) $ '
fi
# === end wild prompt ===
