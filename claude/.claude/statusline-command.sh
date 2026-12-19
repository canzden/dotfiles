#!/usr/bin/env bash
# Claude Code status line
#   ➜ dir  git:(branch*)  [Model]  ▰▰▰▰▱▱▱▱▱▱ 52%  +12 -3  $0.42 · 14m

input=$(cat)

cwd=$(jq -r '.workspace.current_dir // .cwd // empty' <<<"$input")
dirname=$(basename "$cwd")
model=$(jq -r '.model.display_name // empty' <<<"$input")
remaining=$(jq -r '.context_window.remaining_percentage // empty' <<<"$input")
added=$(jq -r '.cost.total_lines_added // 0' <<<"$input")
removed=$(jq -r '.cost.total_lines_removed // 0' <<<"$input")
cost=$(jq -r '.cost.total_cost_usd // empty' <<<"$input")
dur_ms=$(jq -r '.cost.total_duration_ms // empty' <<<"$input")

R=$'\033[0m'; BOLD=$'\033[1m'; DIM=$'\033[38;5;250m'; SEP=$'\033[38;5;240m'
GREEN=$'\033[32m'; CYAN=$'\033[36m'; YELLOW=$'\033[33m'; RED=$'\033[31m'; MAGENTA=$'\033[35m'

# Directory
out="${BOLD}${GREEN}➜${R} ${BOLD}${CYAN}${dirname}${R}"

# Git branch + dirty marker (no optional locks, to avoid hangs)
if branch=$(GIT_OPTIONAL_LOCKS=0 git -C "$cwd" symbolic-ref --short HEAD 2>/dev/null) \
   || branch=$(GIT_OPTIONAL_LOCKS=0 git -C "$cwd" rev-parse --short HEAD 2>/dev/null); then
  dirty=""
  if [ -n "$(GIT_OPTIONAL_LOCKS=0 git -C "$cwd" status --porcelain 2>/dev/null | head -1)" ]; then
    dirty="${YELLOW}*${R}"
  fi
  out+=" ${BOLD}${YELLOW}git:(${RED}${branch}${dirty}${BOLD}${YELLOW})${R}"
fi

# Model
[ -n "$model" ] && out+=" ${MAGENTA}[${model}]${R}"

# Context bar (shows % used; colour shifts as it fills)
if [ -n "$remaining" ]; then
  left=${remaining%.*}
  used=$((100 - left))
  filled=$((used / 10)); [ "$filled" -gt 10 ] && filled=10
  bar=""
  for ((i = 0; i < 10; i++)); do
    if [ "$i" -lt "$filled" ]; then bar+="█"; else bar+="░"; fi
  done
  if   [ "$left" -le 15 ]; then c=$RED
  elif [ "$left" -le 35 ]; then c=$YELLOW
  else c=$DIM; fi
  out+=" ${SEP}│${R} ${c}${bar} ${used}%${R}"
fi

# Subscription limits: 5h session + 7d weekly, with time until reset.
# Fields only exist for Pro/Max plans after the first API response.
fmt_reset() {
  local secs=$(( $1 - $(date +%s) ))
  [ "$secs" -le 0 ] && { printf 'now'; return; }
  local d=$((secs / 86400)) h=$(( (secs % 86400) / 3600 )) m=$(( (secs % 3600) / 60 ))
  if   [ "$d" -gt 0 ]; then printf '%dd%dh' "$d" "$h"
  elif [ "$h" -gt 0 ]; then printf '%dh%dm' "$h" "$m"
  else printf '%dm' "$m"; fi
}
limit_part() {  # label used_pct resets_at
  [ -z "$2" ] && return
  local p=${2%.*} c=$DIM
  if   [ "$p" -ge 90 ]; then c=$RED
  elif [ "$p" -ge 70 ]; then c=$YELLOW; fi
  local s="${c}$1 ${p}%"
  [ -n "$3" ] && s+=" ($(fmt_reset "${3%.*}"))"
  printf '%s%s' "$s" "$R"
}
h5=$(limit_part 5h "$(jq -r '.rate_limits.five_hour.used_percentage // empty' <<<"$input")" "$(jq -r '.rate_limits.five_hour.resets_at // empty' <<<"$input")")
d7=$(limit_part 7d "$(jq -r '.rate_limits.seven_day.used_percentage // empty' <<<"$input")" "$(jq -r '.rate_limits.seven_day.resets_at // empty' <<<"$input")")
[ -n "$h5" ] && out+=" ${SEP}│${R} $h5"
[ -n "$d7" ] && out+=" $d7"

# Lines changed this session
if [ "${added:-0}" -gt 0 ] || [ "${removed:-0}" -gt 0 ]; then
  out+=" ${SEP}│${R} ${GREEN}+${added}${R} ${RED}-${removed}${R}"
fi

# Cost + duration
tail_parts=""
if [ -n "$cost" ] && [ "$cost" != "0" ]; then
  tail_parts+=$(printf '$%.2f' "$cost")
fi
if [ -n "$dur_ms" ] && [ "$dur_ms" -gt 0 ] 2>/dev/null; then
  mins=$((dur_ms / 60000))
  if [ "$mins" -ge 60 ]; then d="$((mins / 60))h$((mins % 60))m"; else d="${mins}m"; fi
  [ -n "$tail_parts" ] && tail_parts+=" · "
  tail_parts+="$d"
fi
[ -n "$tail_parts" ] && out+=" ${SEP}│${R} ${DIM}${tail_parts}${R}"

printf '%s' "$out"
