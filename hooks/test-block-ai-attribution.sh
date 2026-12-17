#!/bin/bash
# Regression tests for block-ai-attribution.sh. Usage: test-block-ai-attribution.sh [hook-path]
HOOK="${1:-$HOME/.claude/hooks/block-ai-attribution.sh}"
D=$(mktemp -d)
T="Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
printf 'fix\n\n%s\n' "$T" > "$D/msg.txt"
printf 'fix\n' > "$D/clean.txt"
fail=0
check() {  # expected command
  got=$(jq -n --arg c "$2" --arg d "$D" '{tool_input:{command:$c},cwd:$d}' | "$HOOK" | jq -r '.hookSpecificOutput.permissionDecision // "allow"')
  [ -z "$got" ] && got=allow
  if [ "$got" = "$1" ]; then printf 'ok    %-5s %s\n' "$got" "${2:0:80}"; else printf 'FAIL  want %s got %s: %s\n' "$1" "$got" "${2:0:80}"; fail=1; fi
}
check deny  "git commit -m \"x\" -m \"$T\""
check deny  "git -c user.name=\"Owner\" -c user.email=x commit -q -m \"x

$T\""
check deny  "git -C /tmp/repo commit --amend -F msg.txt"
check deny  "git commit --file=msg.txt"
check deny  "git commit -F \"$D/msg.txt\""
check deny  "cd repo && git commit -qm \"Generated with Claude Code\""
check deny  "git --git-dir=.git commit -m \"$T\""
check deny  "git tag -a v1 -m \"$T\""
check deny  "git merge --no-ff topic -m \"$T\""
check deny  "gh pr create --body \"🤖 Generated with [Claude Code](https://claude.com/claude-code)\""
check deny  "gh release create v1 --notes-file msg.txt"
check deny  "gh pr edit 3 --body-file msg.txt"
check allow "git commit -m \"normal message\""
check allow "git commit -F clean.txt"
check allow "rg -n \"Co-Authored-By: Claude\" ."
check allow "git log --grep \"Co-Authored-By: Claude\""
check allow "echo \"$T\" >> notes.md"
check allow "git status"
rm -rf "$D"
exit $fail
