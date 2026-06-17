# === bear_prompt.sh ===
# Works on both bash and zsh

_bear_state=0
_cmd_count=0
_last_exit=0

_pick_bear() {
    _last_exit=$?
    if (( _last_exit == 0 )); then
        _cmd_count=$(( _cmd_count + 1 ))
        if (( _cmd_count % 10 == 0 )); then
            local roll=$(( RANDOM % 6 + 1 ))
            if (( roll % 2 == 1 )); then
                _bear_state=$(( RANDOM % 5 + 1 ))
            else
                _bear_state=0
            fi
        fi
    fi
}

_bear_face() {
    case $_bear_state in
        0) face="ʕ•ᴥ•ʔ"  ;;
        1) face="ʕ◉ᴥ◉ʔ"  ;;
        2) face="ʕ-ᴥ-ʔ"  ;;
        3) face="ʕ°ᴥ°ʔ"  ;;
        4) face="ʕ⊙ᴥ⊙ʔ"  ;;
        5) face="ʕ≧ᴥ≦ʔ"  ;;
    esac

    local brown="\e[38;5;130m"
    local dkgreen="\e[38;5;28m"
    local reset="\e[0m"

    if [ $_last_exit -eq 0 ]; then
        printf "\[${dkgreen}\]\W\[${reset}\] \[${brown}\]${face}\[${reset}\]"
    else
        printf "\[${brown}\]ʕ×ᴥ×ʔ\[${reset}\]"
    fi
}

if [ -n "$ZSH_VERSION" ]; then
    setopt PROMPT_SUBST
    precmd() { _pick_bear; }
    _bear_face_zsh() {
        case $_bear_state in
            0) face="ʕ•ᴥ•ʔ"  ;;
            1) face="ʕ◉ᴥ◉ʔ"  ;;
            2) face="ʕ-ᴥ-ʔ"  ;;
            3) face="ʕ°ᴥ°ʔ"  ;;
            4) face="ʕ⊙ᴥ⊙ʔ"  ;;
            5) face="ʕ≧ᴥ≦ʔ"  ;;
        esac
        if [ $_last_exit -eq 0 ]; then
            printf "%%F{28}%s%%f %%F{130}%s%%f" "%1~" "$face"
        else
            printf "%%F{130}ʕ×ᴥ×ʔ%%f"
        fi
    }
    PS1='$(_bear_face_zsh) $ '
else
    PROMPT_COMMAND='_pick_bear'
    PS1='$(_bear_face) $ '
fi
# === end bear prompt ===
