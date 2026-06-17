# === bear_prompt.sh ===
# Works on both bash and zsh
# Position: 0=right (preferred), 1=left, 2=middle (rare ~2%)
# Within switching: always prefers moving toward right

_bear_state=0
_bear_color=0
_bear_ear_color=0
_bear_green=3
_bear_pos=0         # 0=right, 1=left, 2=middle
_bear_count=0
_bear_exit=0
_bear_interval=5

_BEAR_POOL_SIZE=21
_BEAR_COLOR_POOL=28
_BEAR_EAR_POOL=10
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

_pick_bear_pos() {
    # Roll 1-100:
    #   1-2   → middle (2%)
    #   3-75  → right  (73%) — stronger pull when currently left/middle
    #   76-100→ left   (25%) — only if not already right
    local roll=$(( RANDOM % 100 + 1 ))
    if   (( roll <= 2  )); then
        _bear_pos=2                              # middle (rare)
    elif (( roll <= 75 )); then
        _bear_pos=0                              # right (preferred)
    else
        if (( _bear_pos == 0 )); then
            _bear_pos=0                          # stay right if already there
        else
            _bear_pos=1                          # left only if coming from left/middle
        fi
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
            _drift_green
            _pick_bear_pos
            _pick_bear_interval
        fi
    fi
}

_pick_bear_interval

_bear_get_face() {
    case $_bear_state in
        0)  echo "ʕ•ᴥ•ʔ"  ;;  1)  echo "ʕ•ᴥ•ʔ"  ;;
        2)  echo "ʕ·ᴥ·ʔ"  ;;  3)  echo "ʕ·ᴥ·ʔ"  ;;
        4)  echo "ʕ°ᴥ°ʔ"  ;;  5)  echo "ʕ°ᴥ°ʔ"  ;;
        6)  echo "ʕ-ᴥ-ʔ"  ;;  7)  echo "ʕ-ᴥ-ʔ"  ;;
        8)  echo "ʕ♥ᴥ♥ʔ"  ;;  9)  echo "ʕ♥ᴥ♥ʔ"  ;;
        10) echo "ʕ◉ᴥ◉ʔ"  ;;  11) echo "ʕ⊙ᴥ⊙ʔ"  ;;
        12) echo "ʕ≧ᴥ≦ʔ"  ;;  13) echo "ʕ^ᴥ^ʔ"  ;;
        14) echo "ʕ￫ᴥ￩ʔ"  ;;  15) echo "ʕ˘ᴥ˘ʔ"  ;;
        16) echo "ʕ¬ᴥ¬ʔ"  ;;  17) echo "ʕ×ᴥ×ʔ"  ;;
        18) echo "ʕ✿ᴥ✿ʔ"  ;;  19) echo "ʕ☆ᴥ☆ʔ"  ;;
        20) echo "ʕ≖ᴥ≖ʔ"  ;;  *)  echo "ʕ•ᴥ•ʔ"  ;;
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

    precmd() {
        _pick_bear
        local face=$(_bear_get_face)
        local body=$(_bear_body_color)
        local ear=$(_bear_ear_accent "$body")
        local gc=$(_bear_green_color)
        local colored_face

        if [ "$ear" = "$body" ]; then
            colored_face="%F{${body}}${face}%f"
        else
            colored_face="%F{${ear}}ʕ%F{${body}}${face[2,-2]}%F{${ear}}ʔ%f"
        fi

        if [ $_bear_exit -eq 0 ]; then
            local dir="${(%):-%1~}"   # current dir name
            local half1="${dir[1,(( ${#dir} / 2 ))]}"
            local half2="${dir[(( ${#dir} / 2 + 1 )),-1]}"
            case $_bear_pos in
                0) PS1="%F{${gc}}%1~%f ${colored_face} $ "              ;;  # right
                1) PS1="${colored_face} %F{${gc}}%1~%f $ "              ;;  # left
                2) PS1="%F{${gc}}${half1}%f${colored_face}%F{${gc}}${half2}%f $ " ;;  # middle
            esac
        else
            PS1="%F{${body}}ʕ×ᴥ×ʔ%f $ "
        fi
    }

else
    PROMPT_COMMAND='_pick_bear'

    _bear_prompt_bash() {
        local face=$(_bear_get_face)
        local body=$(_bear_body_color)
        local ear=$(_bear_ear_accent "$body")
        local gc=$(_bear_green_color)
        local r="\[\e[0m\]"
        local colored_face

        if [ "$ear" = "$body" ]; then
            colored_face="\[\e[38;5;${body}m\]${face}${r}"
        else
            local inner="${face:1:-1}"
            colored_face="\[\e[38;5;${ear}m\]ʕ\[\e[38;5;${body}m\]${inner}\[\e[38;5;${ear}m\]ʔ${r}"
        fi

        if [ $_bear_exit -eq 0 ]; then
            local dir="${PWD##*/}"
            [ -z "$dir" ] && dir="/"
            local half1="${dir:0:(( ${#dir} / 2 ))}"
            local half2="${dir:(( ${#dir} / 2 ))}"
            local gc_code="\[\e[38;5;${gc}m\]"
            case $_bear_pos in
                0) printf "%s\\W%s %s"    "$gc_code" "$r" "$colored_face" ;;
                1) printf "%s %s\\W%s"    "$colored_face" "$gc_code" "$r" ;;
                2) printf "%s%s%s%s%s%s%s" "$gc_code" "$half1" "$r" "$colored_face" "$gc_code" "$half2" "$r" ;;
            esac
        else
            printf "\[\e[38;5;${body}m\]ʕ×ᴥ×ʔ${r}"
        fi
    }

    PS1='$(_bear_prompt_bash) $ '
fi
# === end bear prompt ===
