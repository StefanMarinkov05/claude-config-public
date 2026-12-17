#!/usr/bin/env bash
# SessionStart hook: tell Claude whether this project has a skill profile
# (written by the skill-fit skill). No profile -> one line asking Claude to run
# skill-fit. Profile -> one short line with its phase, so a phase change is noticed.
# Silent outside projects ($HOME, ~/.claude, plain folders) and never blocks.
set -u
input="$(cat)"
cwd="$(printf '%s' "$input" | python3 -I -c 'import json,sys
try: print(json.load(sys.stdin).get("cwd",""))
except Exception: print("")' 2>/dev/null)"
[ -n "$cwd" ] || cwd="$PWD"

root="$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null)" || root=""
if [ -z "$root" ]; then
  for m in CLAUDE.md .claude/settings.json composer.json package.json pyproject.toml go.mod Cargo.toml pom.xml build.gradle build.gradle.kts; do
    [ -e "$cwd/$m" ] && { root="$cwd"; break; }
  done
fi
[ -n "$root" ] || exit 0
case "$root" in "$HOME"|"$HOME/.claude"|"$HOME/.claude/"*) exit 0 ;; esac

profile="$root/.claude/skill-profile.json"
if [ -f "$profile" ]; then
  msg="$(python3 -I -c 'import json,sys
p=json.load(open(sys.argv[1]))
on=[k for k,v in p.get("overrides",{}).items() if v=="on"]
print("Skill profile for this project: phase=%s (set %s; on: %s). If the work has clearly moved to another phase, run the skill-fit skill." % (p.get("phase","?"), p.get("date","?"), ", ".join(on) or "-"))' "$profile" 2>/dev/null)" || msg="Skill profile at $profile is unreadable; run the skill-fit skill to rewrite it."
else
  msg="This project ($root) has no skill profile yet. Before the first substantial task, run the skill-fit skill, as described under \"Skill profiles\" in ~/.claude/CLAUDE.md."
fi
python3 -I -c 'import json,sys; print(json.dumps({"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":sys.argv[1]}}))' "$msg"
