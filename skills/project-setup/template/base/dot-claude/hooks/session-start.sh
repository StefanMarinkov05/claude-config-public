#!/usr/bin/env bash
# SessionStart (startup, resume, clear, compact): print HANDOFF.md's "Now" block so the
# current state sits at the end of the context, also right after /compact.
set -u
root="${CLAUDE_PROJECT_DIR:-$PWD}"
f="$root/HANDOFF.md"
[ -f "$f" ] || exit 0
now="$(awk '/^## Now/{f=1;next} /^## /{f=0} f' "$f" | sed '/^\s*$/d' | head -15)"
[ -n "$now" ] || exit 0
printf 'HANDOFF.md, current state (read the whole file before starting):\n%s\n' "$now"
