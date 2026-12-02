#!/bin/bash
# Rofi power menu. Reboot/shutdown/logout ask for confirmation.
lock="󰌾  Lock"; logout="󰍃  Logout"; suspend="󰤄  Suspend"
reboot="󰜉  Reboot"; shutdown="󰐥  Shutdown"

confirm() {
    [[ "$(printf 'No\nYes' | rofi -dmenu -i -p "$1?")" == "Yes" ]]
}

choice=$(printf '%s\n' "$lock" "$suspend" "$logout" "$reboot" "$shutdown" \
    | rofi -dmenu -i -p "Power")

case "$choice" in
    "$lock")     i3lock -c 1e1e2e ;;
    "$suspend")  systemctl suspend ;;
    "$logout")   confirm "Logout"   && i3-msg exit ;;
    "$reboot")   confirm "Reboot"   && systemctl reboot ;;
    "$shutdown") confirm "Shutdown" && systemctl poweroff ;;
esac
