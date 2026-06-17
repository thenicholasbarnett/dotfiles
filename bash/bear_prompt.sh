# === bear_prompt.sh ===
# Works on both bash and zsh
# - Face rolls on exponential interval (linear up to 7, decaying tail)
# - Color cycles through brown/dark/polar shades independently
# - Position rolls independently: 75% same side, 25% flip

_bear_state=0
_bear_color=0
_bear_face_left=0
_bear_count=0
_bear_exit=0
_bear_interval=5

_BEAR_COLOR_POOL=20   # heavily skewed toward browns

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

            # Face roll — 50% chance of changing
            local froll=$(( RANDOM % 6 + 1 ))
            if (( froll % 2 == 1 )); then
                _bear_state=$(( RANDOM % _BEAR_POOL_SIZE ))
            fi

            # Color roll — always picks new shade independently
            _bear_color=$(( RANDOM % _BEAR_COLOR_POOL ))

            # Position roll — 75% stay same side, 25% flip
            local proll=$(( RANDOM % 4 ))
            if (( proll == 0 )); then
                _bear_face_left=$(( _bear_face_left == 0 ? 1 : 0 ))
            fi

            _pick_bear_interval
        fi
    fi
}

_pick_bear_interval

_BEAR_POOL_SIZE=21

_bear_get_face() {
    case $_bear_state in
        # Classic weighted (appear more often via multiple slots)
        0)  echo "ʕ•ᴥ•ʔ"  ;;   # classic
        1)  echo "ʕ•ᴥ•ʔ"  ;;   # classic (double weight)
        2)  echo "ʕ·ᴥ·ʔ"  ;;   # subtle/normal
        3)  echo "ʕ·ᴥ·ʔ"  ;;   # subtle/normal (double weight)
        4)  echo "ʕ°ᴥ°ʔ"  ;;   # chill
        5)  echo "ʕ°ᴥ°ʔ"  ;;   # chill (double weight)
        6)  echo "ʕ-ᴥ-ʔ"  ;;   # sleepy
        7)  echo "ʕ-ᴥ-ʔ"  ;;   # sleepy (double weight)
        # Less common variants
        8)  echo "ʕ◉ᴥ◉ʔ"  ;;   # wide-eyed
        9)  echo "ʕ⊙ᴥ⊙ʔ"  ;;   # spooked
        10) echo "ʕ≧ᴥ≦ʔ"  ;;   # excited
        11) echo "ʕ^ᴥ^ʔ"  ;;   # happy
        12) echo "ʕ￫ᴥ￩ʔ"  ;;   # cross-eyed
        13) echo "ʕ˘ᴥ˘ʔ"  ;;   # content
        14) echo "ʕ¬ᴥ¬ʔ"  ;;   # smug
        15) echo "ʕ×ᴥ×ʔ"  ;;   # grumpy (not the error bear, just grumpy)
        16) echo "ʕ✿ᴥ✿ʔ"  ;;   # floral
        17) echo "ʕ♥ᴥ♥ʔ"  ;;   # lovey (double weight)
        # Extra slot for heart eyes
        20) echo "ʕ♥ᴥ♥ʔ"  ;;   # lovey
        18) echo "ʕ☆ᴥ☆ʔ"  ;;   # starry
        19) echo "ʕ≖ᴥ≖ʔ"  ;;   # suspicious
        *)  echo "ʕ•ᴥ•ʔ"  ;;
    esac
}

# Color pool: 14/20 browns, 4/20 darks, 2/20 polar
# Browns: 0-13, Darks: 14-17, Polar: 18-19
_bear_zsh_color() {
    case $_bear_color in
        0)  echo "130" ;;   # warm brown
        1)  echo "130" ;;   # warm brown (double weight)
        2)  echo "94"  ;;   # dark brown
        3)  echo "94"  ;;   # dark brown (double weight)
        4)  echo "137" ;;   # caramel
        5)  echo "137" ;;   # caramel (double weight)
        6)  echo "180" ;;   # tan
        7)  echo "180" ;;   # tan (double weight)
        8)  echo "101" ;;   # muted brown
        9)  echo "131" ;;   # rosy brown
        10) echo "166" ;;   # burnt sienna
        11) echo "172" ;;   # golden brown
        12) echo "136" ;;   # dark gold brown
        13) echo "95"  ;;   # deep muted brown
        14) echo "58"  ;;   # very dark brown
        15) echo "52"  ;;   # near black brown
        16) echo "232" ;;   # almost black
        17) echo "235" ;;   # dark grey
        18) echo "253" ;;   # near white (polar)
        19) echo "255" ;;   # white (polar)
        *)  echo "130" ;;
    esac
}

_bear_bash_color() {
    case $_bear_color in
        0)  echo "130" ;; 1)  echo "130" ;; 2)  echo "94"  ;;
        3)  echo "94"  ;; 4)  echo "137" ;; 5)  echo "137" ;;
        6)  echo "180" ;; 7)  echo "180" ;; 8)  echo "101" ;;
        9)  echo "131" ;; 10) echo "166" ;; 11) echo "172" ;;
        12) echo "136" ;; 13) echo "95"  ;; 14) echo "58"  ;;
        15) echo "52"  ;; 16) echo "232" ;; 17) echo "235" ;;
        18) echo "253" ;; 19) echo "255" ;; *)  echo "130" ;;
    esac
}

if [ -n "$ZSH_VERSION" ]; then
    # ── zsh ──────────────────────────────────────────────────────────────
    setopt PROMPT_SUBST

    precmd() {
        _pick_bear
        local face=$(_bear_get_face)
        local color=$(_bear_zsh_color)
        local loc="%F{28}%1~%f"
        local colored_face="%F{${color}}${face}%f"

        if [ $_bear_exit -eq 0 ]; then
            if [ $_bear_face_left -eq 1 ]; then
                PS1="${colored_face} ${loc} $ "
            else
                PS1="${loc} ${colored_face} $ "
            fi
        else
            PS1="%F{${color}}ʕ×ᴥ×ʔ%f $ "
        fi
    }

else
    # ── bash ─────────────────────────────────────────────────────────────
    PROMPT_COMMAND='_pick_bear'

    _bear_prompt_bash() {
        local face=$(_bear_get_face)
        local color=$(_bear_bash_color)
        local r="\[\e[0m\]"
        local loc="\[\e[38;5;28m\]\W${r}"
        local colored_face="\[\e[38;5;${color}m\]${face}${r}"

        if [ $_bear_exit -eq 0 ]; then
            if [ $_bear_face_left -eq 1 ]; then
                printf "%s %s" "$colored_face" "$loc"
            else
                printf "%s %s" "$loc" "$colored_face"
            fi
        else
            printf "\[\e[38;5;${color}m\]ʕ×ᴥ×ʔ${r}"
        fi
    }

    PS1='$(_bear_prompt_bash) $ '
fi
# === end bear prompt ===
