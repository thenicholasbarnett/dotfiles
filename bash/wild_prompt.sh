# === wild_prompt.sh ===
# Three independent random rolls each interval:
#   1. which face
#   2. which color scheme (some single, some multicolor)
#   3. which side of the directory (left 25%, right 75%)
# Directory color rotates through a readable color wheel each interval

_wild_state=0
_wild_color=0
_wild_face_left=0
_wild_dir_hue=0     # position on the directory color wheel (0-11)
_wild_count=0
_wild_exit=0
_wild_interval=5

_WILD_POOL_SIZE=35
_WILD_COLOR_POOL=20
_WILD_HUE_MAX=11    # 12 stops around the wheel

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
            # Step dir hue forward 1 or 2 stops around the wheel
            local hstep=$(( RANDOM % 2 + 1 ))
            _wild_dir_hue=$(( (_wild_dir_hue + hstep) % (_WILD_HUE_MAX + 1) ))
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


# Readable color wheel for directory — 12 stops, no dark/unreadable colors
# Warm → cool → warm, all mid-brightness, good contrast on dark terminals
_wild_dir_color() {
    case $_wild_dir_hue in
        0)  echo "179" ;;   # honey gold
        1)  echo "215" ;;   # warm peach
        2)  echo "209" ;;   # coral
        3)  echo "218" ;;   # soft pink
        4)  echo "183" ;;   # lavender
        5)  echo "117" ;;   # sky blue
        6)  echo "152" ;;   # soft teal
        7)  echo "157" ;;   # soft mint
        8)  echo "107" ;;   # olive green
        9)  echo "71"  ;;   # medium green
        10) echo "136" ;;   # warm amber
        11) echo "172" ;;   # golden
        *)  echo "179" ;;
    esac
}

if [ -n "$ZSH_VERSION" ]; then
    setopt PROMPT_SUBST

    precmd() {
        _pick_wild
        local face=$(_wild_get_face)
        local dc=$(_wild_dir_color)
        local loc="%F{${dc}}%1~%f"
        local colored_face

        if [ $_wild_exit -ne 0 ]; then
            PS1="%F{196}(×_×)%f $ "
            return
        fi

        # 20 color schemes — some single, some multicolor
        # Color schemes — warmer, higher contrast, more readable
        # Single colors: 0-9, Multicolor: 10-19
        case $_wild_color in
            0)  colored_face="%F{172}${face}%f"                                                 ;;  # golden
            1)  colored_face="%F{209}${face}%f"                                                 ;;  # coral
            2)  colored_face="%F{183}${face}%f"                                                 ;;  # soft lavender
            3)  colored_face="%F{215}${face}%f"                                                 ;;  # warm peach
            4)  colored_face="%F{179}${face}%f"                                                 ;;  # honey gold
            5)  colored_face="%F{152}${face}%f"                                                 ;;  # soft teal
            6)  colored_face="%F{218}${face}%f"                                                 ;;  # soft pink
            7)  colored_face="%F{117}${face}%f"                                                 ;;  # sky blue
            8)  colored_face="%F{157}${face}%f"                                                 ;;  # soft mint
            9)  colored_face="%F{222}${face}%f"                                                 ;;  # warm yellow
            # multicolor — warm harmonious combos
            10) colored_face="%F{218}${face[1,2]}%F{209}${face[3,-3]}%F{218}${face[-2,-1]}%f"  ;;  # pink/coral/pink
            11) colored_face="%F{179}${face[1,2]}%F{172}${face[3,-3]}%F{179}${face[-2,-1]}%f"  ;;  # honey/gold/honey
            12) colored_face="%F{183}${face[1,2]}%F{218}${face[3,-3]}%F{183}${face[-2,-1]}%f"  ;;  # lavender/pink/lavender
            13) colored_face="%F{152}${face[1,2]}%F{117}${face[3,-3]}%F{152}${face[-2,-1]}%f"  ;;  # teal/sky/teal
            14) colored_face="%F{215}${face[1,2]}%F{209}${face[3,-3]}%F{215}${face[-2,-1]}%f"  ;;  # peach/coral/peach
            15) colored_face="%F{222}${face[1,2]}%F{179}${face[3,-3]}%F{222}${face[-2,-1]}%f"  ;;  # yellow/honey/yellow
            16) colored_face="%F{157}${face[1,2]}%F{152}${face[3,-3]}%F{157}${face[-2,-1]}%f"  ;;  # mint/teal/mint
            17) colored_face="%F{209}${face[1,2]}%F{215}${face[3,-3]}%F{209}${face[-2,-1]}%f"  ;;  # coral/peach/coral
            18) colored_face="%F{117}${face[1,2]}%F{183}${face[3,-3]}%F{117}${face[-2,-1]}%f"  ;;  # sky/lavender/sky
            19) colored_face="%F{218}${face[1,2]}%F{222}${face[3,-3]}%F{218}${face[-2,-1]}%f"  ;;  # pink/yellow/pink
            *)  colored_face="%F{172}${face}%f"                                                 ;;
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
        local dc=$(_wild_dir_color)
        local loc="\[\e[38;5;${dc}m\]\W\[\e[0m\]"
        local r="\[\e[0m\]"
        local colored_face

        if [ $_wild_exit -ne 0 ]; then
            printf "\[\e[1;31m\](×_×)\[\e[0m\]"
            return
        fi

        local c1 c2
        case $_wild_color in
            0)  colored_face="\[\e[38;5;172m\]${face}${r}" ;;  # golden
            1)  colored_face="\[\e[38;5;209m\]${face}${r}" ;;  # coral
            2)  colored_face="\[\e[38;5;183m\]${face}${r}" ;;  # soft lavender
            3)  colored_face="\[\e[38;5;215m\]${face}${r}" ;;  # warm peach
            4)  colored_face="\[\e[38;5;179m\]${face}${r}" ;;  # honey gold
            5)  colored_face="\[\e[38;5;152m\]${face}${r}" ;;  # soft teal
            6)  colored_face="\[\e[38;5;218m\]${face}${r}" ;;  # soft pink
            7)  colored_face="\[\e[38;5;117m\]${face}${r}" ;;  # sky blue
            8)  colored_face="\[\e[38;5;157m\]${face}${r}" ;;  # soft mint
            9)  colored_face="\[\e[38;5;222m\]${face}${r}" ;;  # warm yellow
            10) colored_face="\[\e[38;5;218m\]${face:0:2}\[\e[38;5;209m\]${face:2:-2}\[\e[38;5;218m\]${face: -2}${r}" ;;
            11) colored_face="\[\e[38;5;179m\]${face:0:2}\[\e[38;5;172m\]${face:2:-2}\[\e[38;5;179m\]${face: -2}${r}" ;;
            12) colored_face="\[\e[38;5;183m\]${face:0:2}\[\e[38;5;218m\]${face:2:-2}\[\e[38;5;183m\]${face: -2}${r}" ;;
            13) colored_face="\[\e[38;5;152m\]${face:0:2}\[\e[38;5;117m\]${face:2:-2}\[\e[38;5;152m\]${face: -2}${r}" ;;
            14) colored_face="\[\e[38;5;215m\]${face:0:2}\[\e[38;5;209m\]${face:2:-2}\[\e[38;5;215m\]${face: -2}${r}" ;;
            15) colored_face="\[\e[38;5;222m\]${face:0:2}\[\e[38;5;179m\]${face:2:-2}\[\e[38;5;222m\]${face: -2}${r}" ;;
            16) colored_face="\[\e[38;5;157m\]${face:0:2}\[\e[38;5;152m\]${face:2:-2}\[\e[38;5;157m\]${face: -2}${r}" ;;
            17) colored_face="\[\e[38;5;209m\]${face:0:2}\[\e[38;5;215m\]${face:2:-2}\[\e[38;5;209m\]${face: -2}${r}" ;;
            18) colored_face="\[\e[38;5;117m\]${face:0:2}\[\e[38;5;183m\]${face:2:-2}\[\e[38;5;117m\]${face: -2}${r}" ;;
            19) colored_face="\[\e[38;5;218m\]${face:0:2}\[\e[38;5;222m\]${face:2:-2}\[\e[38;5;218m\]${face: -2}${r}" ;;
            *)  colored_face="\[\e[38;5;172m\]${face}${r}" ;;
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
