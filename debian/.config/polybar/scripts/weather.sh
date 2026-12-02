#!/bin/bash
# Polybar weather module (wttr.in, location from IP — same source as tmux-weather).
#   weather.sh          -> long-running: prints weather, refreshes every 15 min
#   weather.sh toggle   -> flip °F/°C and refresh the bar immediately
UNIT_FILE="$HOME/.cache/polybar-weather-unit"
PID_FILE="${XDG_RUNTIME_DIR:-/tmp}/polybar-weather.pid"

if [[ "$1" == "toggle" ]]; then
    [[ "$(cat "$UNIT_FILE" 2>/dev/null)" == "C" ]] && echo F > "$UNIT_FILE" || echo C > "$UNIT_FILE"
    [[ -f "$PID_FILE" ]] && kill -USR1 "$(cat "$PID_FILE")" 2>/dev/null
    exit 0
fi

icon_for() {
    local c="${1,,}"
    case "$c" in
        *thunder*)                            echo "󰖓" ;;
        *snow*|*sleet*|*ice*|*blizzard*)      echo "󰖘" ;;
        *rain*|*drizzle*|*shower*)            echo "󰖗" ;;
        *fog*|*mist*|*haze*)                  echo "󰖑" ;;
        *partly*)                             echo "󰖕" ;;
        *cloud*|*overcast*)                   echo "󰖐" ;;
        *sun*|*clear*)                        echo "󰖙" ;;
        *)                                    echo "󰖐" ;;
    esac
}

update() {
    local unit flag out cond temp
    unit=$(cat "$UNIT_FILE" 2>/dev/null); [[ "$unit" == "C" ]] && flag=m || flag=u
    out=$(curl -sf -m 10 "https://wttr.in/?format=%C|%t&$flag")
    if [[ -z "$out" || "$out" != *"|"* || "$out" == *"Unknown"* ]]; then
        echo "󰖐 --"; return
    fi
    cond=$(echo "${out%%|*}" | xargs); temp="${out#*|}"; temp="${temp#+}"
    echo "$(icon_for "$cond") $temp"
}

echo $$ > "$PID_FILE"
trap 'kill $SLEEP_PID 2>/dev/null' USR1
while true; do
    update
    sleep 900 & SLEEP_PID=$!
    wait $SLEEP_PID
done
