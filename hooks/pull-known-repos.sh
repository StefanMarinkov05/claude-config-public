#!/usr/bin/env bash
# SessionStart hook: fast-forward-only pull of repos the owner works in from multiple devices
# (zarathustra, claude-config itself), so a session on this machine always starts on
# the latest pushed state instead of silently working from a stale local copy.
#
# Safety: `git pull --ff-only` refuses outright if the local branch has diverged (local
# commits not on origin) or if there are uncommitted changes that conflict — it never
# merges, rebases or discards anything. A repo that can't fast-forward is left alone and
# reported, never forced.
set -u

REPOS=(
  "$HOME/Projects/Zarathustra/systems/4 Craft"
  "$HOME/.claude"
)

for repo in "${REPOS[@]}"; do
  [ -d "$repo/.git" ] || continue
  branch="$(git -C "$repo" symbolic-ref --quiet --short HEAD 2>/dev/null)" || continue
  remote="$(git -C "$repo" config --get "branch.$branch.remote" 2>/dev/null)" || continue
  [ -n "$remote" ] || continue

  git -C "$repo" fetch -q "$remote" "$branch" 2>/dev/null || continue

  local_rev="$(git -C "$repo" rev-parse HEAD 2>/dev/null)"
  remote_rev="$(git -C "$repo" rev-parse "$remote/$branch" 2>/dev/null)"
  [ "$local_rev" = "$remote_rev" ] && continue   # already current, nothing to say

  if git -C "$repo" merge-base --is-ancestor HEAD "$remote/$branch" 2>/dev/null; then
    if git -C "$repo" pull --ff-only -q "$remote" "$branch" 2>/dev/null; then
      echo "pulled ${repo#$HOME/}: $(git -C "$repo" log -1 --format=%s)"
    else
      echo "NOTE: ${repo#$HOME/} is behind origin/$branch but could not fast-forward (local changes present) — pull manually" >&2
    fi
  else
    echo "NOTE: ${repo#$HOME/} has local commits not on origin/$branch — push or rebase manually" >&2
  fi
done

exit 0
