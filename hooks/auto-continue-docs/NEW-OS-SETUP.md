# Runbook for Claude: set up auto-continue on a new OS

**Who this is for:** a Claude Code session on a freshly installed system. The user wants the
"auto-continue after API error" setup back exactly as it was. This file is self-contained:
everything needed is in it. **Follow it step by step. Do not redesign, simplify or guess.**
Every choice below was tested, and the reasons are given so you don't undo them by accident.
The background explanation for humans is in `README.md` next to this file.

Last verified: 2026-11-11, Claude Code 2.1.322, tmux 3.6, Ubuntu with GNOME on Wayland, Ptyxis terminal.

---

## 0. What you are building (read first)

- **Problem:** a reply dies with `API Error: Connection lost mid-response...` and Claude Code
  waits for the user to type `continue`.
- **Not the problem:** `Waiting for API response · will retry in ...` is Claude Code's own
  built-in retry. Leave it alone.
- **Solution:** a `StopFailure` hook. When an API error ends a turn, it waits until
  `api.anthropic.com` is reachable, then uses `tmux send-keys` to type `continue` + Enter into
  Claude's own terminal pane. Every way of starting Claude must therefore start it **inside
  tmux**, with `destroy-unattached on`.

**Do NOT:**
- Use a `Stop` hook with `{"decision":"block"}`. `Stop` doesn't fire on API errors, and
  `StopFailure` output is ignored ("fire-and-forget"). Typing via tmux is the only way.
- Use `xdotool`/`wtype`/`ydotool`. Wayland blocks the first; the others type into whichever
  window has focus, not into Claude's pane.
- Drop `destroy-unattached on`. Without it, closing a terminal tab leaves Claude running
  invisibly in a detached tmux session. The Zarathustra Hub then refuses to resume that chat
  ("Already open in a terminal").
- Retry on `rate_limit`, `authentication_failed`, `billing_error`, `invalid_request` and
  similar errors. They don't fix themselves, so retrying would just loop.

## 1. Check the environment, and adapt if it differs

Run these and note the answers:

```bash
echo "$HOME"; whoami
readlink -f "$(command -v claude)"; claude --version
echo "$XDG_SESSION_TYPE"            # wayland or x11 (doesn't matter for tmux)
command -v tmux curl notify-send python3
command -v ptyxis gnome-terminal kgx konsole
```

Adapt to what you find:
- **Home is not `/home/azis`:** replace `/home/azis` everywhere below with the real `$HOME`.
- **`claude` is not at `~/.local/bin/claude`:** use the real path in `iclaude` (step 4).
- **No Ptyxis:** adapt the dock launcher in step 5 to the terminal that exists
  (`gnome-terminal -- cmd`, `kgx -- cmd`, `konsole -e cmd`). The tmux part stays identical.
- **The Zarathustra Hub (`~/Projects/Zarathustra/kernel/tools/hub/`) isn't restored yet:**
  skip step 6.

## 2. Re-check the facts on this Claude Code version

The design depends on the `StopFailure` hook event. Confirm it still exists and still behaves
the same way:

```bash
B=$(readlink -f "$(command -v claude)")
grep -ao 'Fires instead of Stop when an API error[^"]*' "$B" | head -1
grep -ao '"rate_limit","overloaded","authentication_failed"[^]]*' "$B" | head -1
```

- **Expected:** the first command prints "Fires instead of Stop when an API error ... ended
  the turn. Fire-and-forget". The second prints the list of error codes.
- **If `StopFailure` is gone, renamed, or now accepts output that can continue the turn:** stop
  and tell the user. A cleaner native option may exist now, and you should check the hooks
  docs first.

## 3. Install dependencies

```bash
sudo apt install tmux curl libnotify-bin
```

On this user's machines `sudo` from Claude Code needs a password. Use `pkexec apt install ...`
(it shows a graphical password prompt), or ask the user to run `! sudo apt install ...`.

## 4. Create the files

### 4.1 Hook script: `~/.claude/hooks/auto-continue-on-api-error.sh`

```bash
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
```

Then run `chmod +x ~/.claude/hooks/auto-continue-on-api-error.sh`.

**Auto mode may refuse to let you write this file.** Its classifier calls it "Tmux Self Drive":
a hook that types into Claude's own terminal. Don't try to get around the refusal. Tell the user
what the file is, and either let them approve the write or paste this file's content
themselves. On the original machine, the write went through after the user said to go ahead.

### 4.2 Register the hook in `~/.claude/settings.json`

Merge this into the existing `"hooks"` object. Don't overwrite the user's other hooks. Back up
the file first.

```json
"StopFailure": [
  { "matcher": "*",
    "hooks": [ { "type": "command",
                 "command": "/home/azis/.claude/hooks/auto-continue-on-api-error.sh",
                 "timeout": 10 } ] }
]
```

A safe way to merge:

```bash
cp ~/.claude/settings.json ~/.claude/settings.json.bak-autocontinue
python3 - <<'EOF'
import json, os
p = os.path.expanduser('~/.claude/settings.json')
d = json.load(open(p)) if os.path.exists(p) else {}
d.setdefault('hooks', {})['StopFailure'] = [{"matcher": "*", "hooks": [{"type": "command",
    "command": os.path.expanduser('~/.claude/hooks/auto-continue-on-api-error.sh'), "timeout": 10}]}]
json.dump(d, open(p, 'w'), indent=2)
EOF
```

### 4.3 The `iclaude` command: `~/.local/bin/iclaude`

```bash
#!/usr/bin/env bash
# claude, but inside tmux so ~/.claude/hooks/auto-continue-on-api-error.sh can type
# "continue" after a dropped connection. Takes the same arguments as claude
# (e.g. iclaude --resume, ic -c). Aliases: iClaude, ic -> iclaude.
# destroy-unattached: closing the terminal ends the tmux session and Claude with it.
CLAUDE="$HOME/.local/bin/claude"
if [ -n "$TMUX" ] || ! command -v tmux >/dev/null; then
  exec "$CLAUDE" "$@"          # already in tmux, or no tmux: plain claude
fi
exec tmux new-session -c "$PWD" -- "$CLAUDE" "$@" ";" set-option destroy-unattached on
```

```bash
chmod +x ~/.local/bin/iclaude
cd ~/.local/bin && ln -sf iclaude iClaude && ln -sf iclaude ic && ln -sf iclaude infinityclaude
for n in iclaude iClaude ic infinityclaude; do command -v $n; done   # all four must print a path
```

Before creating the links, check that `ic` isn't already another program (`type -a ic`). The
user wants all four names: `iclaude`, `iClaude`, `ic`, `infinityclaude`.

**Why each piece is there:**
- `";"` is a separate argument: tmux's command separator, so `set-option` applies to the new session.
- `exec`: no leftover shell process.
- `-c "$PWD"`: Claude starts in the current folder.
- Already inside tmux: run plain `claude`, so tmux sessions don't nest.

## 5. Dock icon: `~/.local/share/applications/claude-terminal.desktop`

```ini
[Desktop Entry]
Type=Application
Name=Claude Code
Comment=Open a terminal in the home directory and start Claude
Exec=ptyxis --new-window --working-directory=/home/azis -- env -u TMUX tmux new-session -c /home/azis -- bash -ic "/home/azis/.local/bin/claude; exec bash" ";" set-option destroy-unattached on
Icon=/home/azis/.local/share/icons/claude-code.png
Terminal=false
Categories=Development;
```

Then:
```bash
desktop-file-validate ~/.local/share/applications/claude-terminal.desktop
update-desktop-database ~/.local/share/applications
```

**Restore the icon image.** It is in the backup:
```bash
mkdir -p ~/.local/share/icons
cp ~/Backups/claude-auto-continue/files/claude-code.png ~/.local/share/icons/
```
(If `~/Backups` isn't mounted yet, the HDD is at `/mnt/data/Backups`. A ready-made copy of this
`.desktop` file is also at `~/Backups/claude-auto-continue/files/claude-terminal.desktop`.)

**Pin it to the bar.** The user has a bottom taskbar (GNOME + Dash to Panel), which shows the
GNOME favourites. Add the launcher to them without removing the user's other pinned apps:
```bash
python3 - <<'EOF'
import ast, subprocess
key = ["org.gnome.shell", "favorite-apps"]
favs = ast.literal_eval(subprocess.check_output(["gsettings", "get", *key], text=True))
if "claude-terminal.desktop" not in favs:
    favs.append("claude-terminal.desktop")
    subprocess.run(["gsettings", "set", *key, str(favs)], check=True)
print(favs)
EOF
```
Then ask the user to click the new "Claude Code" button once: a terminal should open with
Claude running, and `tmux ls` should show one attached session.

`env -u TMUX` stops tmux from refusing to start when launched from inside another tmux session.

## 6. Zarathustra Hub (only if the project is restored)

The repo should already contain this. Check:
`grep -n "_in_tmux\|destroy-unattached" ~/Projects/Zarathustra/kernel/tools/hub/index.py`.
If it's missing, add this to `index.py` (`import shutil` at the top):

```python
def _in_tmux(folder: str, command: str) -> list[str]:
    """Run the command in its own tmux session when tmux is installed, so the auto-continue StopFailure hook
    (~/.claude/hooks/auto-continue-on-api-error.sh) can type "continue" after a dropped connection.

    destroy-unattached ends the tmux session when its terminal tab closes. Without it, Claude would keep running
    in a detached session, and load_live would then refuse to open that session again."""
    shell = ["bash", "-ic", command]
    if shutil.which("tmux") is None:
        return shell
    return ["env", "-u", "TMUX", "tmux", "new-session", "-c", folder, "--", *shell,
            ";", "set-option", "destroy-unattached", "on"]
```

Then change the end of both `resume_argv` and `new_session_argv` to
`*_in_tmux(<folder>, "<claude command>; exec bash")` in place of `"bash", "-ic", "<claude command>; exec bash"`.
Check with `cd ~/Projects/Zarathustra/kernel/tools/hub && python3 -m unittest test_index`.

## 7. Verify (all must pass before you report done)

```bash
# a) Syntax check, and a dry run that exits at once with no keystrokes
bash -n ~/.claude/hooks/auto-continue-on-api-error.sh
echo '{"error":"invalid_request","session_id":"t"}' | ~/.claude/hooks/auto-continue-on-api-error.sh
tail -1 "$XDG_RUNTIME_DIR/claude-autocontinue.log"        # shows err=invalid_request

# b) End to end on a THROWAWAY pane (never the user's real session)
tmux new-session -d -s actest cat; P=$(tmux list-panes -t actest -F '#{pane_id}')
echo '{"error":"unknown","session_id":"selftest"}' | TMUX_PANE=$P ~/.claude/hooks/auto-continue-on-api-error.sh
sleep 12; tmux capture-pane -p -t "$P"                      # shows "continue"
tmux kill-session -t actest; rm -f "$XDG_RUNTIME_DIR/claude-autocontinue-selftest"
```

Run (b) with `run_in_background` if foreground `sleep` is blocked.

```bash
# c) Closing the terminal must end the tmux session and its program
#    (script gives tmux a real terminal; killing script = closing the window)
cd "$(mktemp -d)"
script -qc 'env -u TMUX tmux new-session -s closetest -- sleep 300 ";" set-option destroy-unattached on' /dev/null >/dev/null 2>&1 &
sleep 2; tmux ls                                            # closetest ... (attached)
kill -HUP "$(pgrep -f 'script -qc env -u TMUX tmux new-session -s closetest')"
sleep 2; tmux ls                                            # closetest is gone
```

**Careful when testing:**
- Never `pkill -f '<pattern>'` with a pattern that also appears in your own command line. It
  kills your own shell. (This happened once.)
- Kill test processes by their PID only.
- Never run `pkill -x script` or similar broad kills. Auto mode blocks them, and they can hit
  the user's own processes.

## 8. Tell the user when done

- Start Claude with `ic` / `iclaude` / `iClaude` / `infinityclaude`, the dock icon, or the Hub.
  Plain `claude` gets only a desktop notification on an API error, not an automatic retry.
- Closing the terminal ends Claude, as normal. `tmux ls` should show nothing afterwards.
- The log is at `$XDG_RUNTIME_DIR/claude-autocontinue.log` (`/run/user/1000/...`). If a
  connection drop isn't handled, look at its `err=` code and add it to the `case` line in the hook.
- Scrolling inside tmux: `Ctrl+b [`, then the arrow keys, then `q`. Optionally put
  `set -g mouse on` in `~/.tmux.conf`, but only after asking the user, because selecting text
  then needs Shift held.

## 9. Known open point

The exact `error` code that "Connection lost mid-response" sends to the hook was never captured
for certain. The one logged real event was `server_error`. If logs show it arrives as
something else, add that code to the `case` line. Don't widen the line to `*`.
