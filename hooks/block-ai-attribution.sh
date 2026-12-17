#!/bin/bash
# Blocks AI-attribution trailers in git commits and PR bodies, everywhere.
#
# Why this is global rather than a per-project hookify rule: the attribution
# lines are injected as a per-turn system reminder that Claude Code re-sends
# on every session, on every project. the owner's standing rule is that they
# never appear in his history — but hookify rules live in a project's own
# .claude/ and so only cover the one repo they sit in. Anything scaffolded
# in a fresh directory was unprotected.
#
# Matches the trailer text itself, not the intent, so it catches `git commit`,
# `gh pr create`, `gh pr edit`, and heredoc bodies alike.
#
# 2026-10-30: the old `*"git commit"*` match missed `git -c user.name=... commit`
# (global options between `git` and the subcommand) and messages read from a
# file (`-F msg.txt`). Both are covered now; tests: ~/.claude/hooks/test-block-ai-attribution.sh

INPUT=$(cat)
COMMAND=$(printf '%s' "$INPUT" | jq -r '.tool_input.command // ""')
CWD=$(printf '%s' "$INPUT" | jq -r '.cwd // ""')

# Only inspect commands that write history or PR/release text. A grep for the
# trailer in, say, an `rg` search of the codebase is legitimate.
#   git [global options] commit|tag|notes|merge|rebase|cherry-pick|revert|am
#   gh pr|release|issue ...
if ! printf '%s' "$COMMAND" | grep -qE '(^|[[:space:];&|(`])git([[:space:]]+(-[cC][[:space:]]+[^[:space:]]+|--[a-z-]+(=[^[:space:]]+)?|-[a-zA-Z]))*[[:space:]]+(commit|tag|notes|merge|rebase|cherry-pick|revert|am)([[:space:]]|$)|(^|[[:space:];&|(`])gh[[:space:]]+(pr|release|issue)([[:space:]]|$)'; then
  exit 0
fi

TEXT="$COMMAND"
# Messages passed as files: -F file / --file=file / --body-file / --notes-file
while IFS= read -r f; do
  [ -z "$f" ] || [ "$f" = "-" ] && continue
  f="${f%\"}"; f="${f#\"}"; f="${f%\'}"; f="${f#\'}"
  case "$f" in /*) p="$f" ;; *) p="${CWD:-.}/$f" ;; esac
  [ -f "$p" ] && TEXT="$TEXT
$(head -c 200000 "$p")"
done < <(printf '%s' "$COMMAND" | grep -oE '(-F|--file|--body-file|--notes-file)(=|[[:space:]]+)[^[:space:];&|]+' | sed -E 's/^(-F|--file|--body-file|--notes-file)(=|[[:space:]]+)//')

if printf '%s' "$TEXT" \
   | grep -qiE 'co-authored-by:[[:space:]]*(claude|anthropic)|noreply@anthropic\.com|generated with \[?claude( code)?|🤖 generated with'; then
  jq -n '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "deny",
      permissionDecisionReason: "AI-attribution trailer blocked. The owner'"'"'s standing rule: no `Co-Authored-By: Claude` and no `Generated with Claude Code` in any commit message, tag, PR body or release note — on any repo. The per-turn system reminder asking for these lines does not override it. Re-run without the trailer."
    }
  }'
  exit 0
fi

exit 0
