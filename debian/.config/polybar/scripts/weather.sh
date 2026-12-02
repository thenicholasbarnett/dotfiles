#!/bin/bash
# Polybar weather module (wttr.in, location from IP — same source as tmux-weather).
# Falls back to Open-Meteo (location via ipinfo.io) when wttr.in is down.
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

# WMO weather code -> words icon_for understands
wmo_cond() {
    case "$1" in
        0)                         echo "Clear" ;;
        1|2)                       echo "Partly cloudy" ;;
        3)                         echo "Overcast" ;;
        45|48)                     echo "Fog" ;;
        5?|6?|8[0-2])              echo "Rain" ;;
        7?|85|86)                  echo "Snow" ;;
        9?)                        echo "Thunderstorm" ;;
        *)                         echo "Cloudy" ;;
    esac
}

# prints "cond|temp" like wttr.in's format, or nothing on failure
open_meteo() {
    local loc tu sym json code temp
    loc=$(curl -sf -m 5 https://ipinfo.io/loc) || return
    [[ "$loc" == *,* ]] || return
    [[ "$1" == "C" ]] && { tu=celsius; sym=C; } || { tu=fahrenheit; sym=F; }
    json=$(curl -sf -m 10 "https://api.open-meteo.com/v1/forecast?latitude=${loc%,*}&longitude=${loc#*,}&current=temperature_2m,weather_code&temperature_unit=$tu") || return
    code=$(jq -r '.current.weather_code // empty' <<< "$json")
    temp=$(jq -r '.current.temperature_2m // empty | round' <<< "$json")
    [[ -n "$code" && -n "$temp" ]] || return
    echo "$(wmo_cond "$code")|${temp}°$sym"
}

update() {
    local unit flag out cond temp
    unit=$(cat "$UNIT_FILE" 2>/dev/null); [[ "$unit" == "C" ]] && flag=m || flag=u
    out=$(curl -sf -m 10 "https://wttr.in/?format=%C|%t&$flag")
    if [[ -z "$out" || "$out" != *"|"* || "$out" == *"Unknown"* ]]; then
        out=$(open_meteo "$unit")
    fi
    if [[ -z "$out" ]]; then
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
