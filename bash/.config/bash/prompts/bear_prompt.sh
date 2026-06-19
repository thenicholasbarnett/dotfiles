# === bear_prompt.sh ===
# Works on both bash and zsh

_bear_state=0
_bear_color=0
_bear_ear_color=0
_bear_eye_color=0
_bear_green=3
_bear_pos=0
_bear_split=0
_bear_count=0
_bear_exit=0
_bear_interval=5

_BEAR_POOL_SIZE=20   # removed ʕ×ᴥ×ʔ from pool
_BEAR_COLOR_POOL=28
_BEAR_EAR_POOL=10
_BEAR_EYE_POOL=20
_BEAR_GREEN_MAX=8

_pick_bear_interval() {
    local roll=$(( RANDOM % 100 + 1 ))
    if   (( roll <= 60 )); then _bear_interval=$(( RANDOM % 5 + 3  ))
    elif (( roll <= 80 )); then _bear_interval=$(( RANDOM % 3 + 8  ))
    elif (( roll <= 93 )); then _bear_interval=$(( RANDOM % 5 + 11 ))
    elif (( roll <= 98 )); then _bear_interval=$(( RANDOM % 10 + 16))
    else                        _bear_interval=$(( RANDOM % 15 + 26))
    fi
}

_drift_green() {
    local roll=$(( RANDOM % 100 + 1 ))
    local step=0
    if   (( roll <= 60 )); then step=0
    elif (( roll <= 75 )); then step=1
    elif (( roll <= 90 )); then step=-1
    elif (( roll <= 95 )); then step=2
    else                        step=-2
    fi
    _bear_green=$(( _bear_green + step ))
    (( _bear_green < 0 )) && _bear_green=0
    (( _bear_green > _BEAR_GREEN_MAX )) && _bear_green=$_BEAR_GREEN_MAX
}

_gaussian_split() {
    local len=$1
    if (( len <= 2 )); then _bear_split=1; return; fi
    local s=$(( (RANDOM % (len+1)) + (RANDOM % (len+1)) + (RANDOM % (len+1)) + (RANDOM % (len+1)) ))
    local idx=$(( s / 4 ))
    (( idx < 1 )) && idx=1
    (( idx > len-1 )) && idx=$(( len - 1 ))
    _bear_split=$idx
}

_pick_bear_pos() {
    local roll=$(( RANDOM % 100 + 1 ))
    if (( roll <= 10 )); then
        _bear_pos=2
    elif (( _bear_pos == 0 )); then
        if (( roll <= 73 )); then _bear_pos=0; else _bear_pos=1; fi
    elif (( _bear_pos == 1 )); then
        if (( roll <= 83 )); then _bear_pos=0; else _bear_pos=1; fi
    else
        if (( roll <= 83 )); then _bear_pos=0; else _bear_pos=1; fi
    fi
}

_pick_bear() {
    _bear_exit=$?
    if (( _bear_exit == 0 )); then
        _bear_count=$(( _bear_count + 1 ))
        if (( _bear_count >= _bear_interval )); then
            _bear_count=0
            local froll=$(( RANDOM % 6 + 1 ))
            if (( froll % 2 == 1 )); then
                _bear_state=$(( RANDOM % _BEAR_POOL_SIZE ))
            fi
            _bear_color=$(( RANDOM % _BEAR_COLOR_POOL ))
            _bear_ear_color=$(( RANDOM % _BEAR_EAR_POOL ))
            _bear_eye_color=$(( RANDOM % _BEAR_EYE_POOL ))
            _pick_bear_pos
            _pick_bear_interval
        fi
    fi
}

_pick_bear_interval

# Face pool — ʕ×ᴥ×ʔ removed (error-only), 20 faces total
_bear_get_face() {
    case $_bear_state in
        0)  echo "ʕ•ᴥ•ʔ"  ;;  1)  echo "ʕ•ᴥ•ʔ"  ;;   # classic x2
        2)  echo "ʕ·ᴥ·ʔ"  ;;  3)  echo "ʕ·ᴥ·ʔ"  ;;   # subtle x2
        4)  echo "ʕ°ᴥ°ʔ"  ;;  5)  echo "ʕ°ᴥ°ʔ"  ;;   # chill x2
        6)  echo "ʕ-ᴥ-ʔ"  ;;  7)  echo "ʕ-ᴥ-ʔ"  ;;   # sleepy x2
        8)  echo "ʕ♥ᴥ♥ʔ"  ;;  9)  echo "ʕ♥ᴥ♥ʔ"  ;;   # lovey x2
        10) echo "ʕ◉ᴥ◉ʔ"  ;;  11) echo "ʕ⊙ᴥ⊙ʔ"  ;;
        12) echo "ʕ≧ᴥ≦ʔ"  ;;  13) echo "ʕ^ᴥ^ʔ"  ;;
        14) echo "ʕ￫ᴥ￩ʔ"  ;;  15) echo "ʕ˘ᴥ˘ʔ"  ;;
        16) echo "ʕ¬ᴥ¬ʔ"  ;;  17) echo "ʕ✿ᴥ✿ʔ"  ;;
        18) echo "ʕ☆ᴥ☆ʔ"  ;;  19) echo "ʕ≖ᴥ≖ʔ"  ;;
        *)  echo "ʕ•ᴥ•ʔ"  ;;
    esac
}

# Eye color — returns the eye character to use for both eyes
# Most common: dark brown (natural), then blue, green, then rarer colors
# 40% no override (use face's own eye char as-is, no color change)
_bear_get_eye_char() {
    # We don't swap the char, just return a color code to wrap both eyes
    # "" means no tint — keep body color
    case $_bear_eye_color in
        0|1|2|3|4|5|6|7) echo ""    ;;  # 40% no tint
        8|9|10)           echo "130" ;;  # 15% dark brown
        11|12)            echo "75"  ;;  # 10% blue
        13)               echo "71"  ;;  # 5%  green
        14)               echo "136" ;;  # 5%  hazel
        15)               echo "102" ;;  # 5%  grey
        16)               echo "208" ;;  # 5%  amber
        17)               echo "196" ;;  # 5%  red
        18)               echo "135" ;;  # 5%  violet
        19)               echo "220" ;;  # 5%  gold
        *)                echo ""    ;;
    esac
}

_bear_green_color() {
    case $_bear_green in
        0) echo "22"  ;; 1) echo "28"  ;; 2) echo "29"  ;;
        3) echo "35"  ;; 4) echo "36"  ;; 5) echo "71"  ;;
        6) echo "72"  ;; 7) echo "107" ;; 8) echo "114" ;;
        *) echo "35"  ;;
    esac
}

_bear_body_color() {
    case $_bear_color in
        0)  echo "130" ;;  1)  echo "130" ;;
        2)  echo "94"  ;;  3)  echo "94"  ;;
        4)  echo "137" ;;  5)  echo "137" ;;
        6)  echo "180" ;;  7)  echo "180" ;;
        8)  echo "172" ;;  9)  echo "172" ;;
        10) echo "101" ;;  11) echo "101" ;;
        12) echo "131" ;;  13) echo "166" ;;
        14) echo "136" ;;  15) echo "95"  ;;
        16) echo "138" ;;  17) echo "179" ;;
        18) echo "173" ;;  19) echo "100" ;;
        20) echo "58"  ;;  21) echo "52"  ;;
        22) echo "232" ;;  23) echo "235" ;;
        24) echo "253" ;;  25) echo "255" ;;
        26) echo "251" ;;  27) echo "231" ;;
        *)  echo "130" ;;
    esac
}

_bear_ear_accent() {
    local body=$1
    case $_bear_ear_color in
        0|1|2|3|4|5) echo "$body" ;;
        6)            echo "94"   ;;
        7)            echo "58"   ;;
        8)            echo "52"   ;;
        9)            echo "232"  ;;
        *)            echo "$body";;
    esac
}

if [ -n "$ZSH_VERSION" ]; then
    setopt PROMPT_SUBST

    _bear_dir_wheel=(22 28 29 35 36 65 71 72 78 79 107 108 114 115 150 151 157 158 114 108 72 71 65 36 35 29 28)
    _bear_dir_idx=0

    _bear_build_ps1() {
        local face=$(_bear_get_face)
        local body=$(_bear_body_color)
        local ear=$(_bear_ear_accent "$body")
        local gc=${_bear_dir_wheel[$((_bear_dir_idx + 1))]}
        local eyec=$(_bear_get_eye_char)
        local colored_face

        local f=("${(s::)face}")
        local e_open="${f[1]}"
        local eye="${f[2]}"
        local nose="${f[3]}"
        local e_close="${f[5]}"

        if [ -n "$eyec" ]; then
            colored_face="%F{${ear}}${e_open}%F{${eyec}}${eye}%F{${body}}${nose}%F{${eyec}}${eye}%F{${ear}}${e_close}%f"
        elif [ "$ear" != "$body" ]; then
            colored_face="%F{${ear}}${e_open}%F{${body}}${eye}${nose}${eye}%F{${ear}}${e_close}%f"
        else
            colored_face="%F{${body}}${face}%f"
        fi

        if [ $_bear_exit -eq 0 ]; then
            local dir="${(%):-%1~}"
            local len=${#dir}
            case $_bear_pos in
                0) PS1="%F{${gc}}${dir}%f ${colored_face} " ;;
                1) PS1="${colored_face} %F{${gc}}${dir}%f " ;;
                2)
                    _gaussian_split $len
                    local h1="${dir[1,${_bear_split}]}"
                    local h2="${dir[(( _bear_split + 1 )),-1]}"
                    PS1="%F{${gc}}${h1}%f ${colored_face} %F{${gc}}${h2}%f "
                    ;;
            esac
        else
            PS1="%F{${body}}ʕ×ᴥ×ʔ%f "
        fi
    }

    precmd() {
        _pick_bear
        _bear_build_ps1
    }

    TMOUT=2
    TRAPALRM() {
        _bear_dir_idx=$(( (_bear_dir_idx + 1) % ${#_bear_dir_wheel} ))
        _bear_build_ps1
        zle reset-prompt 2>/dev/null
    }

else
    _bear_dir_wheel=(22 28 29 35 36 65 71 72 78 79 107 108 114 115 150 151 157 158 114 108 72 71 65 36 35 29 28)
    _bear_dir_idx=0

    _bear_prompt_bash() {
        local face=$(_bear_get_face)
        local body=$(_bear_body_color)
        local ear=$(_bear_ear_accent "$body")
        local gc=${_bear_dir_wheel[$_bear_dir_idx]}
        local eyec=$(_bear_get_eye_char)
        local r="\[\e[0m\]"
        local gc_code="\[\e[38;5;${gc}m\]"
        local colored_face

        # In bash, extract eye char as second byte sequence
        # Bear is always: ʕ EYE ᴥ EYE ʔ  (5 unicode chars)
        # Use cut on printf output to get individual chars
        local eye nose
        eye=$(printf '%s' "$face" | cut -c2)
        nose="ᴥ"

        if [ -n "$eyec" ]; then
            colored_face="\[\e[38;5;${ear}m\]ʕ\[\e[38;5;${eyec}m\]${eye}\[\e[38;5;${body}m\]${nose}\[\e[38;5;${eyec}m\]${eye}\[\e[38;5;${ear}m\]ʔ${r}"
        elif [ "$ear" != "$body" ]; then
            local mid="${face:1:${#face}-2}"
            colored_face="\[\e[38;5;${ear}m\]ʕ\[\e[38;5;${body}m\]${mid}\[\e[38;5;${ear}m\]ʔ${r}"
        else
            colored_face="\[\e[38;5;${body}m\]${face}${r}"
        fi

        if [ $_bear_exit -eq 0 ]; then
            local dir="${PWD##*/}"
            [ -z "$dir" ] && dir="/"
            local len=${#dir}
            case $_bear_pos in
                0) printf "%s%s%s %s"    "$gc_code" "$dir" "$r" "$colored_face" ;;
                1) printf "%s %s%s%s"    "$colored_face" "$gc_code" "$dir" "$r" ;;
                2)
                    _gaussian_split $len
                    local h1="${dir:0:${_bear_split}}"
                    local h2="${dir:${_bear_split}}"
                    printf "%s%s%s %s %s%s%s" "$gc_code" "$h1" "$r" "$colored_face" "$gc_code" "$h2" "$r"
                    ;;
            esac
        else
            printf "\[\e[38;5;${body}m\]ʕ×ᴥ×ʔ${r}"
        fi
    }

    _bear_render() {
        _pick_bear
        _bear_dir_idx=$(( (_bear_dir_idx + 1) % ${#_bear_dir_wheel[@]} ))
        PS1="$(_bear_prompt_bash) "
    }
    PROMPT_COMMAND='_bear_render'
fi
# === end bear prompt ===
