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

_BEAR_COLOR_POOL=10   # brown/dark/white shades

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
                _bear_state=$(( RANDOM % 6 ))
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

_bear_get_face() {
    case $_bear_state in
        0) echo "ʕ•ᴥ•ʔ" ;;   # classic
        1) echo "ʕ◉ᴥ◉ʔ" ;;   # wide-eyed
        2) echo "ʕ-ᴥ-ʔ"  ;;   # sleepy
        3) echo "ʕ°ᴥ°ʔ"  ;;   # chill
        4) echo "ʕ⊙ᴥ⊙ʔ" ;;   # spooked
        5) echo "ʕ≧ᴥ≦ʔ"  ;;   # excited
        *) echo "ʕ•ᴥ•ʔ"  ;;
    esac
}

# Brown/dark/polar color schemes
# 0-4: browns and darks, 5-7: mid tones, 8-9: polar/white
_bear_zsh_color() {
    case $_bear_color in
        0) echo "130" ;;   # warm brown
        1) echo "94"  ;;   # dark brown
        2) echo "58"  ;;   # very dark brown
        3) echo "52"  ;;   # near black brown
        4) echo "232" ;;   # almost black
        5) echo "180" ;;   # tan
        6) echo "137" ;;   # caramel
        7) echo "101" ;;   # muted brown
        8) echo "253" ;;   # near white (polar)
        9) echo "255" ;;   # white (polar)
        *) echo "130" ;;
    esac
}

_bear_bash_color() {
    case $_bear_color in
        0) echo "130" ;; 1) echo "94"  ;; 2) echo "58"  ;;
        3) echo "52"  ;; 4) echo "232" ;; 5) echo "180" ;;
        6) echo "137" ;; 7) echo "101" ;; 8) echo "253" ;;
        9) echo "255" ;; *) echo "130" ;;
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
