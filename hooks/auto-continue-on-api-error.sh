#!/usr/bin/env bash
# StopFailure hook: after a transient API/network error (e.g. "Connection lost
# mid-response"), wait until the API is reachable, then type "continue" into
# the Claude Code tmux pane. StopFailure output is ignored by Claude Code, so
# keystroke injection via tmux is the only way to resume.
input=$(cat)
err=$(printf '%s' "$input" | python3 -c 'import sys,json;print(json.load(sys.stdin).get("error","unknown"))' 2>/dev/null)
sid=$(printf '%s' "$input" | python3 -c 'import sys,json;print(json.load(sys.stdin).get("session_id","x"))' 2>/dev/null)

echo "$(date -Is) err=$err pane=${TMUX_PANE:-none}" >> "${XDG_RUNTIME_DIR:-/tmp}/claude-autocontinue.log"

case "$err" in unknown|server_error|overloaded) ;; *) exit 0 ;; esac  # transient only

MAX_TRIES=5; WINDOW=900   # max 5 auto-continues per 15 min per session
state="${XDG_RUNTIME_DIR:-/tmp}/claude-autocontinue-$sid"; now=$(date +%s)
recent=$([ -f "$state" ] && awk -v n="$now" -v w="$WINDOW" 'n-$1<w' "$state")
if [ "$(printf '%s\n' "$recent" | grep -c .)" -ge "$MAX_TRIES" ]; then
  notify-send "Claude Code" "Auto-continue gave up after $MAX_TRIES tries" 2>/dev/null; exit 0; fi
{ printf '%s\n' "$recent" | grep .; echo "$now"; } > "$state"

if [ -z "$TMUX_PANE" ]; then
  notify-send "Claude Code" "API error ($err) - type 'continue' (run claude in tmux for auto-retry)" 2>/dev/null; exit 0; fi

( d=5; for _ in $(seq 60); do sleep $d
    if curl -s -o /dev/null --max-time 8 https://api.anthropic.com; then
      sleep 2; tmux send-keys -t "$TMUX_PANE" -l "continue"; tmux send-keys -t "$TMUX_PANE" Enter; exit; fi
    [ $d -lt 60 ] && d=$((d*2)); done ) >/dev/null 2>&1 & disown
exit 0
