# === wild_prompt.sh ===
# Four independent random rolls each interval:
#   1. which face
#   2. which color scheme (some single, some multicolor)
#   3. position (right/left/middle with Gaussian split)
#   4. eye color tint
# Directory color rotates through a readable color wheel each interval

_wild_state=0
_wild_color=0
_wild_eye_color=0
_wild_pos=0
_wild_split=0
_wild_dir_hue=0
_wild_count=0
_wild_exit=0
_wild_interval=5

_WILD_POOL_SIZE=90
_WILD_COLOR_POOL=20
_WILD_EYE_POOL=20
_WILD_HUE_MAX=11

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
            _wild_eye_color=$(( RANDOM % _WILD_EYE_POOL ))
            # Position: sticky with right preference, flat 10% middle
            local proll=$(( RANDOM % 100 + 1 ))
            if (( proll <= 10 )); then
                _wild_pos=2
            elif (( _wild_pos == 0 )); then
                if (( proll <= 73 )); then _wild_pos=0; else _wild_pos=1; fi
            elif (( _wild_pos == 1 )); then
                if (( proll <= 83 )); then _wild_pos=0; else _wild_pos=1; fi
            else
                if (( proll <= 83 )); then _wild_pos=0; else _wild_pos=1; fi
            fi
                # currently middle: 75% go right, 23% go left
                if (( proll <= 77 )); then _wild_pos=0
                else                       _wild_pos=1
                fi
            fi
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
        # ── Bears (weighted classics get two slots) ──────────────────────
        0)  echo "ʕ•ᴥ•ʔ"      ;; 1)  echo "ʕ•ᴥ•ʔ"     ;;  # classic x2
        2)  echo "ʕ·ᴥ·ʔ"      ;; 3)  echo "ʕ°ᴥ°ʔ"     ;;  # subtle, chill
        4)  echo "ʕ-ᴥ-ʔ"      ;; 5)  echo "ʕ♥ᴥ♥ʔ"     ;;  # sleepy, lovey
        6)  echo "ʕ◉ᴥ◉ʔ"      ;; 7)  echo "ʕ⊙ᴥ⊙ʔ"     ;;  # wide, spooked
        8)  echo "ʕ≧ᴥ≦ʔ"      ;; 9)  echo "ʕ^ᴥ^ʔ"     ;;  # excited, happy
        10) echo "ʕ˘ᴥ˘ʔ"      ;; 11) echo "ʕ¬ᴥ¬ʔ"     ;;  # content, smug
        12) echo "ʕ☆ᴥ☆ʔ"      ;; 13) echo "ʕ✿ᴥ✿ʔ"     ;;  # starry, floral
        14) echo "ʕ≖ᴥ≖ʔ"      ;; 15) echo "ʕ￫ᴥ￩ʔ"     ;;  # suspicious, cross

        # ── Cats (weighted classics) ──────────────────────────────────────
        16) echo "=(^.^)="     ;; 17) echo "=(^.^)="    ;;  # classic x2
        18) echo "=(^ω^)="     ;; 19) echo "=(^ω^)="    ;;  # happy x2
        20) echo "=(^-^)="     ;; 21) echo "=(=^.^=)"   ;;  # content, fluffy
        22) echo "=(^o^)="     ;; 23) echo "=(^_^)="    ;;  # surprised, smiling
        24) echo "=(^•ω•^)"    ;; 25) echo "=(^ↄ^)="    ;;  # wide, smirk
        26) echo "=(^◡^)="     ;; 27) echo "=(^∇^)="    ;;  # soft, gleeful
        28) echo "=(≧ω≦)="     ;; 29) echo "=(^人^)="   ;;  # excited, blessed

        # ── Normal happy faces (most weighted — double slots) ────────────
        30) echo "(•‿•)"       ;; 31) echo "(•‿•)"      ;;  # x2
        32) echo "(◕‿◕)"       ;; 33) echo "(◕‿◕)"      ;;  # x2
        34) echo "(^▽^)"       ;; 35) echo "(^▽^)"      ;;  # x2
        36) echo "(^ω^)"       ;; 37) echo "(^ω^)"      ;;  # x2
        38) echo "(⌒‿⌒)"      ;; 39) echo "(⌒‿⌒)"     ;;  # x2
        40) echo "(•ᴗ•)"       ;; 41) echo "(｡◕‿◕｡)"   ;;  # gentle, wholesome
        42) echo "(✿◠‿◠)"     ;; 43) echo "(o^▽^o)"    ;;  # flowery, beaming
        44) echo "(≧▽≦)"       ;; 45) echo "(￣▽￣)"     ;;  # overjoyed, satisfied
        46) echo "(ᵔᴥᵔ)"       ;; 47) echo "(^◡^)"      ;;  # cute, soft smile
        48) echo "(◠‿◠)"       ;; 49) echo "(˘▽˘)"      ;;  # calm, content
        50) echo "(｡♥‿♥｡)"    ;; 51) echo "(≧◡≦)"      ;;  # heart eyes, squeezed
        52) echo "(°▽°)"       ;; 53) echo "(´▽｀)"     ;;  # bright, natural

        # ── Expressive / fun ─────────────────────────────────────────────
        54) echo "(¬‿¬)"       ;; 55) echo "(ᵔᴥᵔ)"      ;;  # smug, cute
        56) echo "(☆▽☆)"       ;; 57) echo "(ﾉ◕ヮ◕)ﾉ"   ;;  # starry, celebrating
        58) echo "(งツ)ว"      ;; 59) echo "(ʘ‿ʘ)"      ;;  # flexing, owl
        60) echo "( ͡° ͜ʖ ͡°)" ;; 61) echo "(¬‿¬)"      ;;  # lenny, smug
        62) echo "(ᗒᗨᗕ)"      ;; 63) echo "(づ｡◕‿‿◕｡)づ" ;; # goofy, huggy
        64) echo "(ノ◕‿◕)ノ"   ;; 65) echo "ヽ(^o^)ノ"    ;;  # raising hands
        66) echo "(✧ω✧)"       ;; 67) echo "(★ω★)"      ;;  # sparkle eyes
        68) echo "(｀∀´)"       ;; 69) echo "(◔_◔)"      ;;  # devious, side-eye
        70) echo "(눈_눈)"      ;; 71) echo "(ಠ_ಠ)"      ;;  # side-eye, disapproval
        72) echo "(>_<)"        ;; 73) echo "(T▽T)"       ;;  # stressed, laughcry
        74) echo "(´；ω；｀)"   ;; 75) echo "(p_q)"       ;;  # sad, crying
        76) echo "(o_O)"        ;; 77) echo "(°o°)"       ;;  # shocked, surprised
        78) echo "(⊙_⊙)"       ;; 79) echo "(⊙ω⊙)"      ;;  # wide-eyed duo

        # ── Silly / weird / rare ─────────────────────────────────────────
        80) echo "(҂◡_◡)"      ;; 81) echo "ᕙ(⇀‸↼‶)ᕗ"  ;;  # villain, flexing
        82) echo "(∩｀-´)⊃━☆ﾟ.*" ;; 83) echo "凸(¬‿¬)凸" ;;  # wizard, rude
        84) echo "(ง •̀_•́)ง"   ;; 85) echo "┌(・。・)┘"   ;;  # fight me, dancing
        86) echo "♪~(´ε｀ )"   ;; 87) echo "(￣▿￣)"     ;;  # singing, smirk
        88) echo "（*＾-＾*）"  ;; 89) echo "(^///^)"     ;;  # shy, blushing

        *)  echo "(•‿•)"       ;;   # fallback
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

# Eye color — same distribution as bear
# 0-7: no tint (40%), 8-10: brown (15%), 11-12: blue (10%)
# 13: green (5%), 14: hazel (5%), 15: grey (5%), 16: amber (5%)
# 17: red (5%), 18: violet (5%), 19: gold (5%)
_wild_eye_color_val() {
    case $_wild_eye_color in
        0|1|2|3|4|5|6|7) echo ""    ;;
        8|9|10)           echo "130" ;;
        11|12)            echo "75"  ;;
        13)               echo "71"  ;;
        14)               echo "136" ;;
        15)               echo "102" ;;
        16)               echo "208" ;;
        17)               echo "196" ;;
        18)               echo "135" ;;
        19)               echo "220" ;;
        *)                echo ""    ;;
    esac
}

# Gaussian split point
_wild_gaussian_split() {
    local len=$1
    if (( len <= 2 )); then _wild_split=1; return; fi
    local s=$(( (RANDOM % (len+1)) + (RANDOM % (len+1)) + (RANDOM % (len+1)) + (RANDOM % (len+1)) ))
    local idx=$(( s / 4 ))
    (( idx < 1 )) && idx=1
    (( idx > len-1 )) && idx=$(( len - 1 ))
    _wild_split=$idx
}

if [ -n "$ZSH_VERSION" ]; then
    setopt PROMPT_SUBST

    precmd() {
        _pick_wild
        local face=$(_wild_get_face)
        local dc=$(_wild_dir_color)
        local eyec=$(_wild_eye_color_val)
        local loc="%F{${dc}}%1~%f"
        local colored_face

        if [ $_wild_exit -ne 0 ]; then
            PS1="%F{196}(×_×)%f $ "
            return
        fi

        # If eye color active, tint the inner chars of the face
        # For faces with brackets: color inner portion with eye tint
        if [ -n "$eyec" ] && [ ${#face} -gt 2 ]; then
            local f_open="${face[1]}"
            local f_inner="${face[2,-2]}"
            local f_close="${face[-1]}"
            face="${f_open}%F{${eyec}}${f_inner}%f${f_close}"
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

        local dir="${(%):-%1~}"
        local len=${#dir}
        case $_wild_pos in
            0) PS1="${loc} ${colored_face} $ "                                                          ;;
            1) PS1="${colored_face} ${loc} $ "                                                          ;;
            2)
                _wild_gaussian_split $len
                local h1="${dir[1,${_wild_split}]}"
                local h2="${dir[(( _wild_split + 1 )),-1]}"
                PS1="%F{${dc}}${h1}%f ${colored_face} %F{${dc}}${h2}%f $ "
                ;;
        esac
    }

else
    # ── bash ─────────────────────────────────────────────────────────────
    PROMPT_COMMAND='_pick_wild'

    _wild_prompt_bash() {
        local face=$(_wild_get_face)
        local dc=$(_wild_dir_color)
        local eyec=$(_wild_eye_color_val)
        local loc="\[\e[38;5;${dc}m\]\W\[\e[0m\]"
        local r="\[\e[0m\]"
        local colored_face

        if [ $_wild_exit -ne 0 ]; then
            printf "\[\e[1;31m\](×_×)\[\e[0m\]"
            return
        fi

        # Apply eye tint to inner chars if active
        if [ -n "$eyec" ] && [ ${#face} -gt 2 ]; then
            local f_open="${face:0:1}"
            local f_inner="${face:1:${#face}-2}"
            local f_close="${face: -1}"
            face="${f_open}\[\e[38;5;${eyec}m\]${f_inner}${r}${f_close}"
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

        local dir="${PWD##*/}"
        [ -z "$dir" ] && dir="/"
        local len=${#dir}
        local dc_code="\[\e[38;5;${dc}m\]"
        case $_wild_pos in
            0) printf "%s %s"           "$loc" "$colored_face"  ;;
            1) printf "%s %s"           "$colored_face" "$loc"  ;;
            2)
                _wild_gaussian_split $len
                local h1="${dir:0:${_wild_split}}"
                local h2="${dir:${_wild_split}}"
                printf "%s%s%s %s %s%s%s" "$dc_code" "$h1" "$r" "$colored_face" "$dc_code" "$h2" "$r"
                ;;
        esac
    }

    PS1='$(_wild_prompt_bash) $ '
fi
# === end wild prompt ===
