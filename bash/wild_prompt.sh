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

# Returns plain face string (no color) — color added by caller
_wild_get_face() {
    case $_wild_state in
        0)  echo "ʕ•ᴥ•ʔ"       ;;
        1)  echo "ʕ◉ᴥ◉ʔ"       ;;
        2)  echo "ʕ-ᴥ-ʔ"        ;;
        3)  echo "ʕ°ᴥ°ʔ"        ;;
        4)  echo "ʕ⊙ᴥ⊙ʔ"       ;;
        5)  echo "ʕ≧ᴥ≦ʔ"        ;;
        6)  echo "ʕ￫ᴥ￩ʔ"        ;;
        7)  echo "ʕ·ᴥ·ʔ"        ;;
        8)  echo "ʕ^ᴥ^ʔ"        ;;
        9)  echo "=(^.^)="       ;;
        10) echo "=(^ω^)="       ;;
        11) echo "=(^-^)="       ;;
        12) echo "=(=^.^=)"      ;;
        13) echo "=(^o^)="       ;;
        14) echo "=(^_^)="       ;;
        15) echo "=(^•ω•^)"      ;;
        16) echo "(•‿•)"         ;;
        17) echo "(ᵔᴥᵔ)"         ;;
        18) echo "(¬‿¬)"         ;;
        19) echo "(◕‿◕)"         ;;
        20) echo "(≧▽≦)"         ;;
        21) echo "(￣▽￣)"        ;;
        22) echo "(^▽^)"         ;;
        23) echo "(ᵒ̷ᴥᵒ̷)"        ;;
        24) echo "(•ᴗ•)"         ;;
        25) echo "(☆▽☆)"         ;;
        26) echo "(⌒‿⌒)"         ;;
        27) echo "(｡◕‿◕｡)"       ;;
        28) echo "(✿◠‿◠)"        ;;
        29) echo "(^ω^)"          ;;
        30) echo "(o^▽^o)"        ;;
        31) echo "(ﾉ◕ヮ◕)ﾉ"       ;;
        32) echo "( ͡° ͜ʖ ͡°)"    ;;
        33) echo "(งツ)ว"         ;;
        34) echo "(ʘ‿ʘ)"          ;;
        *)  echo "ʕ•ᴥ•ʔ"         ;;
    esac
}

# Color index per face state — zsh %F{n} and bash 256-color both use these numbers
_wild_get_color() {
    case $_wild_state in
        0)  echo "130"  ;;   # brown
        1)  echo "51"   ;;   # cyan
        2)  echo "183"  ;;   # lavender
        3)  echo "121"  ;;   # mint
        4)  echo "208"  ;;   # orange
        5)  echo "220"  ;;   # gold
        6)  echo "213"  ;;   # pink
        7)  echo "180"  ;;   # tan
        8)  echo "209"  ;;   # coral
        9)  echo "201"  ;;   # magenta
        10) echo "51"   ;;   # cyan
        11) echo "46"   ;;   # green
        12) echo "183"  ;;   # lavender
        13) echo "208"  ;;   # orange
        14) echo "220"  ;;   # gold
        15) echo "209"  ;;   # coral
        16) echo "46"   ;;   # green
        17) echo "130"  ;;   # brown
        18) echo "201"  ;;   # magenta
        19) echo "51"   ;;   # cyan
        20) echo "220"  ;;   # gold
        21) echo "183"  ;;   # lavender
        22) echo "213"  ;;   # pink
        23) echo "208"  ;;   # orange
        24) echo "121"  ;;   # mint
        25) echo "220"  ;;   # gold
        26) echo "117"  ;;   # sky
        27) echo "213"  ;;   # pink
        28) echo "46"   ;;   # green
        29) echo "51"   ;;   # cyan
        30) echo "209"  ;;   # coral
        31) echo "226"  ;;   # yellow
        32) echo "121"  ;;   # mint
        33) echo "220"  ;;   # gold
        34) echo "183"  ;;   # lavender
        *)  echo "130"  ;;
    esac
}

if [ -n "$ZSH_VERSION" ]; then
    # ── zsh ──────────────────────────────────────────────────────────────
    # Build PS1 directly in precmd — %F{n} only works in PS1, not subshells
    setopt PROMPT_SUBST

    precmd() {
        _pick_wild
        local face=$(_wild_get_face)
        local color=$(_wild_get_color)
        local loc="%F{28}%1~%f"

        if [ $_wild_exit -eq 0 ]; then
            if [ $_wild_face_left -eq 1 ]; then
                PS1="%F{${color}}${face}%f ${loc} $ "
            else
                PS1="${loc} %F{${color}}${face}%f $ "
            fi
        else
            PS1="%F{196}(×_×)%f $ "
        fi
    }

else
    # ── bash ─────────────────────────────────────────────────────────────
    PROMPT_COMMAND='_pick_wild'

    _wild_prompt_bash() {
        local face=$(_wild_get_face)
        local color=$(_wild_get_color)
        local colored_face="\[\e[38;5;${color}m\]${face}\[\e[0m\]"
        local loc="\[\e[38;5;28m\]\W\[\e[0m\]"

        if [ $_wild_exit -eq 0 ]; then
            if [ $_wild_face_left -eq 1 ]; then
                printf "%s %s" "$colored_face" "$loc"
            else
                printf "%s %s" "$loc" "$colored_face"
            fi
        else
            printf "\[\e[1;31m\](×_×)\[\e[0m\]"
        fi
    }

    PS1='$(_wild_prompt_bash) $ '
fi
# === end wild prompt ===
