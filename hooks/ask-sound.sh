#!/bin/bash
# Claude Code "needs you" signal.
#   ask-sound.sh        -> sound, Ptyxis panel icon swapped to a red "?" version, urgent badge
#   ask-sound.sh clear  -> normal icon back, badge off (only when the question/permission is resolved)
# Fired by: PreToolUse AskUserQuestion|ExitPlanMode, Notification permission_prompt|elicitation_dialog (ask);
# UserPromptSubmit, PostToolUse, Stop (clear). Badge = com.canonical.Unity.LauncherEntry signal, which
# Dash to Panel keeps until cleared; focusing Ptyxis also resets the count.
cat >/dev/null   # drain the hook JSON on stdin
APP="application://org.gnome.Ptyxis.desktop"
FLAG="${XDG_RUNTIME_DIR:-/tmp}/claude-ask.flag"

DESKTOP="$HOME/.local/share/applications/org.gnome.Ptyxis.desktop"   # user copy of the system entry
ASK_ICON="$HOME/.local/share/icons/claude/ptyxis-ask.png"             # Ptyxis icon + red "?" badge

# Icon swap through the user icon theme (a .desktop copy made GNOME show a second Ptyxis icon, 2026-11-22):
# The theme is Yaru-dark, and Yaru ships its own Ptyxis PNGs (they beat hicolor), so the badged copies
# (~/.local/share/icons/claude/yaru-ask/<size>/) shadow /usr/share/icons/Yaru/<size>/apps/ from the user
# icon dir; removing them brings the original back.
ASK_SET="$HOME/.local/share/icons/claude/yaru-ask"
USER_YARU="$HOME/.local/share/icons/Yaru"
icon() {  # DISABLED 2026-11-22 (the owner): with the swapped icon the red count badge was not visible
  return 0
  local d
  [ -f "$USER_YARU" ] && rm -f "$USER_YARU"          # never leave a plain file where the theme dir goes
  mkdir -p "$USER_YARU" || return 0
  for d in "$ASK_SET"/*/; do
    d=$(basename "$d")
    if [ "$1" = ask ]; then
      mkdir -p "$USER_YARU/$d/apps" && cp "$ASK_SET/$d/org.gnome.Ptyxis.png" "$USER_YARU/$d/apps/org.gnome.Ptyxis.png"
    else
      rm -f "$USER_YARU/$d/apps/org.gnome.Ptyxis.png"
    fi
  done
  touch -c "$USER_YARU" 2>/dev/null   # bump the dir mtime so GTK rescans (-c: never create a file)
}

badge() {  # badge <count> <true|false>
  gdbus emit --session --object-path /com/canonical/unity/launcherentry/claude \
    --signal com.canonical.Unity.LauncherEntry.Update "$APP" \
    "{'count': <int64 $1>, 'count-visible': <$2>, 'urgent': <$2>}" >/dev/null 2>&1
}

if [ "$1" = clear ]; then
  [ -e "$FLAG" ] || exit 0          # nothing pending: stay cheap on every PostToolUse
  rm -f "$FLAG"; badge 0 false; icon normal; exit 0
fi

# Same sound as the Stop hook ("done"); window-question was too quiet, phone ring too much (2026-11-22)
SOUND="${CLAUDE_ASK_SOUND:-/usr/share/sounds/freedesktop/stereo/complete.oga}"
STAMP="${XDG_RUNTIME_DIR:-/tmp}/claude-ask-sound.stamp"
now=$(date +%s); last=$(cat "$STAMP" 2>/dev/null || echo 0)
if [ $((now - last)) -ge 3 ]; then  # debounce: one question firing two events beeps once
  echo "$now" > "$STAMP"
  # setsid -f: fully detached, so the player survives the hook process being cleaned up
  setsid -f sh -c 'pw-play "$1" || paplay "$1"' sh "$SOUND" </dev/null >/dev/null 2>&1
fi
touch "$FLAG"; badge 1 true; icon ask   # stays until a clear hook fires
exit 0
