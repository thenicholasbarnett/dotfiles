#!/bin/bash
# Polybar bluetooth status.
#   bluetooth.sh          -> print status (polled by polybar)
#   bluetooth.sh toggle   -> turn the adapter on/off
if [[ "$1" == "toggle" ]]; then
    if timeout 3 bluetoothctl show | grep -q 'Powered: yes'; then
        bluetoothctl power off >/dev/null
    else
        bluetoothctl power on >/dev/null
    fi
    exit 0
fi

show=$(timeout 3 bluetoothctl show 2>/dev/null)
if [[ -z "$show" ]]; then
    echo "%{F#45475a}󰂲 n/a%{F-}"; exit 0
fi
if ! grep -q 'Powered: yes' <<<"$show"; then
    echo "%{F#45475a}󰂲 off%{F-}"; exit 0
fi

mapfile -t devs < <(timeout 3 bluetoothctl devices Connected 2>/dev/null | cut -d' ' -f3-)
case ${#devs[@]} in
    0) echo "%{F#89b4fa}󰂯%{F-}" ;;
    1) echo "%{F#89b4fa}󰂱%{F-} ${devs[0]}" ;;
    *) echo "%{F#89b4fa}󰂱%{F-} ${#devs[@]} devices" ;;
esac
