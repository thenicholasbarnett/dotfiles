# === Reactive random bear prompt ===
_bear_state=0
_cmd_count=0
_last_exit=0

_pick_bear() {
    _last_exit=$?                                # capture exit code FIRST
    if (( _last_exit == 0 )); then              # only count successful commands
        _cmd_count=$(( _cmd_count + 1 ))
        if (( _cmd_count % 10 == 0 )); then
            local roll=$(( RANDOM % 6 + 1 ))
            if (( roll % 2 == 1 )); then
                _bear_state=$(( RANDOM % 5 + 1 ))  # pick one of 5 alternates
            else
                _bear_state=0                        # return to classic
            fi
        fi
    fi
}

PROMPT_COMMAND='_pick_bear'

PS1='$(
    case $_bear_state in
        0) face="ʕ•ᴥ•ʔ"  ;;   # classic   (default)
        1) face="ʕ◉ᴥ◉ʔ"  ;;   # wide-eyed
        2) face="ʕ-ᴥ-ʔ"  ;;   # sleepy
        3) face="ʕ°ᴥ°ʔ"  ;;   # chill
        4) face="ʕ⊙ᴥ⊙ʔ"  ;;   # spooked
        5) face="ʕ≧ᴥ≦ʔ"  ;;   # excited
    esac
    if [ $_last_exit -eq 0 ]; then
        echo "\[\e[38;5;28m\]\W\[\e[0m\] \[\e[38;5;130m\]${face}\[\e[0m\]"
    else
        echo "\[\e[38;5;130m\]ʕ×ᴥ×ʔ\[\e[0m\]"
    fi
) $ '
# === end bear prompt ===
