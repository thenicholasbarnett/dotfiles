#!/bin/bash
# Status line styled after ~/.config/starship/starship.toml
# (directory: blue, git branch: gray, git dirty marker: pink,
#  ahead/behind+stash: cyan, python-venv-analog (model name): gray)
# Lines 2-3: 5h session-limit % (yellow) and its reset time (soft red)

input=$(cat)

BLUE='\033[34m'
GRAY='\033[90m'
CYAN='\033[36m'
YELLOW='\033[33m'
PINK='\033[38;5;218m'
SOFTRED='\033[38;5;210m'
RESET='\033[0m'

cwd=$(echo "$input" | jq -r '.workspace.current_dir')
model=$(echo "$input" | jq -r '.model.display_name')
used=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
resets_at=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')

dir="${cwd/#$HOME/~}"
out=$(printf "${BLUE}%s${RESET}" "$dir")

if git -C "$cwd" --no-optional-locks rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  branch=$(git -C "$cwd" --no-optional-locks branch --show-current 2>/dev/null)
  dirty=""
  [ -n "$(git -C "$cwd" --no-optional-locks status --porcelain 2>/dev/null)" ] && dirty="*"

  ab=""
  upstream=$(git -C "$cwd" --no-optional-locks rev-parse --abbrev-ref '@{u}' 2>/dev/null)
  if [ -n "$upstream" ]; then
    counts=$(git -C "$cwd" --no-optional-locks rev-list --left-right --count "$upstream...HEAD" 2>/dev/null)
    behind=$(echo "$counts" | awk '{print $1}')
    ahead=$(echo "$counts" | awk '{print $2}')
    [ -n "$ahead" ] && [ "$ahead" -gt 0 ] 2>/dev/null && ab="${ab}↑${ahead}"
    [ -n "$behind" ] && [ "$behind" -gt 0 ] 2>/dev/null && ab="${ab}↓${behind}"
  fi
  stash=$(git -C "$cwd" --no-optional-locks stash list 2>/dev/null | wc -l | tr -d ' ')
  [ -n "$stash" ] && [ "$stash" -gt 0 ] 2>/dev/null && ab="${ab}≡${stash}"

  if [ -n "$branch" ]; then
    out="${out} $(printf "${GRAY}%s${RESET}" "$branch")"
    [ -n "$dirty" ] && out="${out}$(printf "${PINK}%s${RESET}" "$dirty")"
    [ -n "$ab" ] && out="${out} $(printf "${CYAN}%s${RESET}" "$ab")"
  fi
fi

out="${out} $(printf "${GRAY}%s${RESET}" "$model")"

# session usage on its own line, reset time just below it
if [ -n "$used" ]; then
  out="${out}\n$(printf "${YELLOW}%.0f%% session used${RESET}" "$used")"
  if [ -n "$resets_at" ]; then
    epoch="${resets_at%.*}"
    reset_time=$(date -d "@${epoch}" "+%-I:%M%p" 2>/dev/null || date -r "${epoch}" "+%-I:%M%p" 2>/dev/null)
    reset_time=$(echo "$reset_time" | tr '[:upper:]' '[:lower:]')
    [ -n "$reset_time" ] && out="${out}\n$(printf "${SOFTRED}↻ resets %s${RESET}" "$reset_time")"
  fi
fi

printf "%b" "$out"
