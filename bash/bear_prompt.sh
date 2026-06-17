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

_bear_get_face() {
    case $_bear_state in
        0) echo "ʕ•ᴥ•ʔ" ;;
        1) echo "ʕ◉ᴥ◉ʔ" ;;
        2) echo "ʕ-ᴥ-ʔ"  ;;
        3) echo "ʕ°ᴥ°ʔ"  ;;
        4) echo "ʕ⊙ᴥ⊙ʔ" ;;
        5) echo "ʕ≧ᴥ≦ʔ"  ;;
    esac
}

# Detect shell by checking the current process name
_current_shell=$(ps -p $$ -o comm= 2>/dev/null | tr -d '-')

if [[ "$_current_shell" == *zsh* ]] || [ -n "$ZSH_VERSION" ]; then
    # ── zsh ──────────────────────────────────────────────────────────────
    setopt PROMPT_SUBST
    precmd() { _pick_bear; }

    _bear_prompt_zsh() {
        local face=$(_bear_get_face)
        if [ $_last_exit -eq 0 ]; then
            printf "%%F{28}%%1~%%f %%F{130}%s%%f" "$face"
        else
            printf "%%F{130}ʕ×ᴥ×ʔ%%f"
        fi
    }

    PS1='$(_bear_prompt_zsh) $ '

else
    # ── bash ─────────────────────────────────────────────────────────────
    PROMPT_COMMAND='_pick_bear'

    _bear_prompt_bash() {
        local face=$(_bear_get_face)
        local brown="\[\e[38;5;130m\]"
        local dkgreen="\[\e[38;5;28m\]"
        local reset="\[\e[0m\]"
        if [ $_last_exit -eq 0 ]; then
            printf "%s\\W%s %s%s%s" "$dkgreen" "$reset" "$brown" "$face" "$reset"
        else
            printf "%sʕ×ᴥ×ʔ%s" "$brown" "$reset"
        fi
    }

    PS1='$(_bear_prompt_bash) $ '
fi
# === end bear prompt ===
