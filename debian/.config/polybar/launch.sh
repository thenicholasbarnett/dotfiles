#!/bin/bash
# Kill any running polybar, then start one per monitor
killall -q polybar
while pgrep -u "$UID" -x polybar >/dev/null; do sleep 0.2; done
for m in $(polybar --list-monitors | cut -d: -f1); do
  MONITOR=$m polybar --reload main 2>&1 | tee -a /tmp/polybar-$m.log & disown
done
