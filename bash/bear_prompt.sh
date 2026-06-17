# === bear_prompt.sh ===
# Works on both bash and zsh
# - Face rolls on exponential interval
# - Body color: heavily brown-skewed, occasionally dark or polar
# - Ear color: independent roll, usually matches body, occasionally darker
# - Directory color: drifts through greens, neighboring shades much more likely
# - Position: 75% stays same side, 25% flips

_bear_state=0
_bear_color=0
_bear_ear_color=0
_bear_green=3       # start in middle of green range (0-8)
_bear_face_left=0
_bear_count=0
_bear_exit=0
_bear_interval=5

_BEAR_POOL_SIZE=21
_BEAR_COLOR_POOL=28
_BEAR_EAR_POOL=10
_BEAR_GREEN_MAX=8   # indices 0-8

_pick_bear_interval() {
    local roll=$(( RANDOM % 100 + 1 ))
    if   (( roll <= 60 )); then _bear_interval=$(( RANDOM % 5 + 3  ))
    elif (( roll <= 80 )); then _bear_interval=$(( RANDOM % 3 + 8  ))
    elif (( roll <= 93 )); then _bear_interval=$(( RANDOM % 5 + 11 ))
    elif (( roll <= 98 )); then _bear_interval=$(( RANDOM % 10 + 16))
    else                        _bear_interval=$(( RANDOM % 15 + 26))
    fi
}

# Green drift: 60% stay, 30% step ±1, 10% step ±2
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
            local proll=$(( RANDOM % 4 ))
            if (( proll == 0 )); then
                _bear_face_left=$(( _bear_face_left == 0 ? 1 : 0 ))
            fi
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

# Green shades: 0=darkest → 8=lightest
# Centered around mid-dark greens (indices 2-5) which is where we start
_bear_green_color() {
    case $_bear_green in
        0) echo "22"  ;;   # very dark forest green
        1) echo "28"  ;;   # dark green
        2) echo "29"  ;;   # medium dark green
        3) echo "35"  ;;   # medium green ← default start
        4) echo "36"  ;;   # medium teal-green
        5) echo "71"  ;;   # muted mid green
        6) echo "72"  ;;   # soft medium green
        7) echo "107" ;;   # light olive green
        8) echo "114" ;;   # light green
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
        local loc="%F{${gc}}%1~%f"
        local colored_face

        if [ $_bear_exit -eq 0 ]; then
            if [ "$ear" = "$body" ]; then
                colored_face="%F{${body}}${face}%f"
            else
                colored_face="%F{${ear}}ʕ%F{${body}}${face[2,-2]}%F{${ear}}ʔ%f"
            fi
            if [ $_bear_face_left -eq 1 ]; then
                PS1="${colored_face} ${loc} $ "
            else
                PS1="${loc} ${colored_face} $ "
            fi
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
        local loc="\[\e[38;5;${gc}m\]\W${r}"
        local colored_face

        if [ "$ear" = "$body" ]; then
            colored_face="\[\e[38;5;${body}m\]${face}${r}"
        else
            local inner="${face:1:-1}"
            colored_face="\[\e[38;5;${ear}m\]ʕ\[\e[38;5;${body}m\]${inner}\[\e[38;5;${ear}m\]ʔ${r}"
        fi

        if [ $_bear_exit -eq 0 ]; then
            if [ $_bear_face_left -eq 1 ]; then
                printf "%s %s" "$colored_face" "$loc"
            else
                printf "%s %s" "$loc" "$colored_face"
            fi
        else
            printf "\[\e[38;5;${body}m\]ʕ×ᴥ×ʔ${r}"
        fi
    }

    PS1='$(_bear_prompt_bash) $ '
fi
# === end bear prompt ===
