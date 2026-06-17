# === bear_prompt.sh ===
# Works on both bash and zsh
# - Face rolls on exponential interval
# - Body color: heavily brown-skewed, occasionally dark or polar
# - Ear color: independent roll, usually matches body, occasionally darker/black
# - Position: 75% stays same side, 25% flips

_bear_state=0
_bear_color=0
_bear_ear_color=0
_bear_face_left=0
_bear_count=0
_bear_exit=0
_bear_interval=5

_BEAR_POOL_SIZE=21
_BEAR_COLOR_POOL=28   # expanded browns
_BEAR_EAR_POOL=10     # ear color roll

_pick_bear_interval() {
    local roll=$(( RANDOM % 100 + 1 ))
    if   (( roll <= 60 )); then _bear_interval=$(( RANDOM % 5 + 3  ))
    elif (( roll <= 80 )); then _bear_interval=$(( RANDOM % 3 + 8  ))
    elif (( roll <= 93 )); then _bear_interval=$(( RANDOM % 5 + 11 ))
    elif (( roll <= 98 )); then _bear_interval=$(( RANDOM % 10 + 16))
    else                        _bear_interval=$(( RANDOM % 15 + 26))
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
        0)  echo "ʕ•ᴥ•ʔ"  ;;  1)  echo "ʕ•ᴥ•ʔ"  ;;   # classic x2
        2)  echo "ʕ·ᴥ·ʔ"  ;;  3)  echo "ʕ·ᴥ·ʔ"  ;;   # subtle x2
        4)  echo "ʕ°ᴥ°ʔ"  ;;  5)  echo "ʕ°ᴥ°ʔ"  ;;   # chill x2
        6)  echo "ʕ-ᴥ-ʔ"  ;;  7)  echo "ʕ-ᴥ-ʔ"  ;;   # sleepy x2
        8)  echo "ʕ♥ᴥ♥ʔ"  ;;  9)  echo "ʕ♥ᴥ♥ʔ"  ;;   # lovey x2
        10) echo "ʕ◉ᴥ◉ʔ"  ;;  11) echo "ʕ⊙ᴥ⊙ʔ"  ;;   # wide-eyed, spooked
        12) echo "ʕ≧ᴥ≦ʔ"  ;;  13) echo "ʕ^ᴥ^ʔ"  ;;   # excited, happy
        14) echo "ʕ￫ᴥ￩ʔ"  ;;  15) echo "ʕ˘ᴥ˘ʔ"  ;;   # cross-eyed, content
        16) echo "ʕ¬ᴥ¬ʔ"  ;;  17) echo "ʕ×ᴥ×ʔ"  ;;   # smug, grumpy
        18) echo "ʕ✿ᴥ✿ʔ"  ;;  19) echo "ʕ☆ᴥ☆ʔ"  ;;   # floral, starry
        20) echo "ʕ≖ᴥ≖ʔ"  ;;  *)  echo "ʕ•ᴥ•ʔ"  ;;   # suspicious
    esac
}

# Body color — 0-19 browns (heavily weighted), 20-23 darks, 24-27 polar
_bear_body_color() {
    case $_bear_color in
        0)  echo "130" ;;  1)  echo "130" ;;  # warm brown x2
        2)  echo "94"  ;;  3)  echo "94"  ;;  # dark brown x2
        4)  echo "137" ;;  5)  echo "137" ;;  # caramel x2
        6)  echo "180" ;;  7)  echo "180" ;;  # tan x2
        8)  echo "172" ;;  9)  echo "172" ;;  # golden brown x2
        10) echo "101" ;;  11) echo "101" ;;  # muted brown x2
        12) echo "131" ;;                      # rosy brown
        13) echo "166" ;;                      # burnt sienna
        14) echo "136" ;;                      # dark gold brown
        15) echo "95"  ;;                      # deep muted brown
        16) echo "138" ;;                      # warm greige
        17) echo "179" ;;                      # honey
        18) echo "173" ;;                      # light sienna
        19) echo "100" ;;                      # olive brown
        20) echo "58"  ;;                      # very dark brown
        21) echo "52"  ;;                      # near black brown
        22) echo "232" ;;                      # almost black
        23) echo "235" ;;                      # dark grey
        24) echo "253" ;;                      # near white
        25) echo "255" ;;                      # white
        26) echo "251" ;;                      # light grey polar
        27) echo "231" ;;                      # bright white
        *)  echo "130" ;;
    esac
}

# Ear color — 0-5: matches body (no accent), 6-7: one shade darker, 8-9: near black
# Caller passes body color, we either return same or an accent
_bear_ear_accent() {
    local body=$1
    case $_bear_ear_color in
        0|1|2|3|4|5) echo "$body"  ;;   # 60% match body
        6)            echo "94"    ;;   # 10% dark brown ear
        7)            echo "58"    ;;   # 10% very dark brown ear
        8)            echo "52"    ;;   # 10% near black ear
        9)            echo "232"   ;;   # 10% almost black ear
        *)            echo "$body" ;;
    esac
}

if [ -n "$ZSH_VERSION" ]; then
    setopt PROMPT_SUBST

    precmd() {
        _pick_bear
        local face=$(_bear_get_face)
        local body=$(_bear_body_color)
        local ear=$(_bear_ear_accent "$body")
        local loc="%F{28}%1~%f"

        if [ $_bear_exit -eq 0 ]; then
            # Color ears (first and last char) separately from body if accent
            local colored_face
            if [ "$ear" = "$body" ]; then
                colored_face="%F{${body}}${face}%f"
            else
                # ʕ = first char, ʔ = last char, middle is body color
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
        local r="\[\e[0m\]"
        local loc="\[\e[38;5;28m\]\W${r}"
        local colored_face

        if [ "$ear" = "$body" ]; then
            colored_face="\[\e[38;5;${body}m\]${face}${r}"
        else
            local inner="${face:1:-1}"   # strip first and last char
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
