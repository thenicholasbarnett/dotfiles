# === wild_prompt.sh ===
# A rotating cast of bears, cats, and ASCII faces — now in color!
# Reacts to command success/failure
# Cycles every 10 successful commands

_wild_state=0
_wild_count=0
_wild_exit=0

_WILD_POOL_SIZE=35

_pick_wild() {
    _wild_exit=$?
    if (( _wild_exit == 0 )); then
        _wild_count=$(( _wild_count + 1 ))
        if (( _wild_count % 10 == 0 )); then
            local roll=$(( RANDOM % 6 + 1 ))
            if (( roll % 2 == 1 )); then
                _wild_state=$(( RANDOM % _WILD_POOL_SIZE ))
            fi
        fi
    fi
}

PROMPT_COMMAND='_pick_wild'

# Color shorthand helpers (used inline in face strings)
_c() { printf "\[\e[%sm\]" "$1"; }   # _c 38;5;130 → that color
_r="\[\e[0m\]"                        # reset

PS1='$(
    # color codes
    brown="\[\e[38;5;130m\]"
    tan="\[\e[38;5;180m\]"
    cyan="\[\e[1;36m\]"
    magenta="\[\e[1;35m\]"
    yellow="\[\e[1;33m\]"
    green="\[\e[1;32m\]"
    blue="\[\e[1;34m\]"
    pink="\[\e[38;5;213m\]"
    orange="\[\e[38;5;208m\]"
    lavender="\[\e[38;5;183m\]"
    gold="\[\e[38;5;220m\]"
    mint="\[\e[38;5;121m\]"
    coral="\[\e[38;5;209m\]"
    sky="\[\e[38;5;117m\]"
    reset="\[\e[0m\]"

    case $_wild_state in
        # --- Bears (brown tones) ---
        0)  face="${brown}ʕ•ᴥ•ʔ"                                      ;;  # classic warm brown
        1)  face="${cyan}ʕ◉ᴥ◉ʔ"                                       ;;  # wide-eyed cyan
        2)  face="${lavender}ʕ-ᴥ-ʔ"                                    ;;  # sleepy lavender
        3)  face="${mint}ʕ°ᴥ°ʔ"                                        ;;  # chill mint
        4)  face="${orange}ʕ⊙ᴥ⊙ʔ"                                     ;;  # spooked orange
        5)  face="${gold}ʕ≧ᴥ≦ʔ"                                        ;;  # excited gold
        6)  face="${pink}ʕ￫ᴥ￩ʔ"                                        ;;  # cross-eyed pink
        7)  face="${tan}ʕ·ᴥ·ʔ"                                         ;;  # subtle tan
        8)  face="${coral}ʕ^ᴥ^ʔ"                                       ;;  # happy coral

        # --- Cats (multicolor some) ---
        9)  face="${magenta}=(${yellow}^.^${magenta})="                 ;;  # classic cat magenta/yellow
        10) face="${cyan}=(${pink}^ω^${cyan})="                         ;;  # happy cat cyan/pink
        11) face="${green}=(^-^)="                                       ;;  # content cat green
        12) face="${lavender}=(=${pink}^.^${lavender}=)"                ;;  # fluffy cat lavender/pink
        13) face="${orange}=(^o^)="                                      ;;  # surprised cat orange
        14) face="${gold}=(${cyan}^_^${gold})="                         ;;  # smiling cat gold/cyan
        15) face="${coral}=(^•ω•^)"                                      ;;  # wide-eyed cat coral

        # --- ASCII faces (multicolor heavy) ---
        16) face="${green}(•‿•)"                                         ;;  # happy green
        17) face="${brown}(ᵔᴥᵔ)"                                        ;;  # cute brown
        18) face="${magenta}(¬‿¬)"                                       ;;  # smug magenta
        19) face="${cyan}(◕‿◕)"                                          ;;  # bright-eyed cyan
        20) face="${gold}(≧▽≦)"                                          ;;  # overjoyed gold
        21) face="${lavender}(￣▽￣)"                                     ;;  # satisfied lavender
        22) face="${pink}(^▽^)"                                          ;;  # grinning pink
        23) face="${orange}(ᵒ̷ᴥᵒ̷)"                                      ;;  # scrunchy orange
        24) face="${mint}(•ᴗ•)"                                          ;;  # gentle mint
        25) face="${gold}(☆${cyan}▽${gold}☆)"                           ;;  # starry-eyed gold/cyan
        26) face="${sky}(⌒‿⌒)"                                          ;;  # serene sky blue
        27) face="${pink}(｡${magenta}◕‿◕${pink}｡)"                     ;;  # wholesome pink/magenta
        28) face="${green}(✿${yellow}◠‿◠${green})"                      ;;  # flowery green/yellow
        29) face="${cyan}(^ω^)"                                          ;;  # classic happy cyan
        30) face="${coral}(o^▽^o)"                                       ;;  # beaming coral
        31) face="${yellow}(ﾉ${orange}◕ヮ◕${yellow})ﾉ"                  ;;  # celebrating yellow/orange
        32) face="${mint}( ͡°${sky} ͜ʖ${mint} ͡°)"                      ;;  # lenny mint/sky
        33) face="${gold}(ง${orange}ツ${gold})ว"                         ;;  # flexing gold/orange
        34) face="${lavender}(ʘ‿ʘ)"                                      ;;  # owl-eyed lavender
        *)  face="${brown}ʕ•ᴥ•ʔ"                                        ;;  # fallback
    esac

    if [ $_wild_exit -eq 0 ]; then
        echo "${face}${reset}"
    else
        echo "\[\e[1;31m\](×_×)${reset}"
    fi
) \[\e[1;36m\]\h\[\e[0m\] $ '
# === end wild prompt ===
