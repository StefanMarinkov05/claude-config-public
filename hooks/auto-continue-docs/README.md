# Auto-continue after Claude Code API errors

**Purpose.** When a Claude Code reply dies with
`API Error: Connection lost mid-response. The response above may be incomplete.`
the session should resume by itself instead of waiting for someone to type `continue`.

**Status.** Built and verified on 2026-11-10/11 against Claude Code **2.1.322**, tmux **3.6**,
Ubuntu (GNOME on Wayland, Ptyxis terminal). First real catch: 2026-11-11 10:01, `server_error`.

> **For the next Claude:** this file is the source of truth. Do not re-derive the design and do
> not "simplify" it into a Stop hook: that cannot work (see §2). Before rebuilding on a new Claude
> Code version, re-check the facts in §2 with the commands in §6.

---

## 1. The two kinds of API failure

| What you see | Who handles it |
|---|---|
| `Waiting for API response · will retry in 2m 5s · check your network` | **Claude Code itself.** The request failed *before* any reply arrived. It retries with growing waits (`CLAUDE_CODE_MAX_RETRIES`). Nothing to do. |
| `API Error: Connection lost mid-response...` (or another API error that ends the turn) | **Nobody, by default.** Part of the reply had already arrived, so Claude Code ends the turn and waits for you. **This system handles this case.** |

## 2. Why it has to be done this way (verified facts)

1. Claude Code has a hook event **`StopFailure`**: *"Fires instead of Stop when an API error
   ended the turn. Fire-and-forget: hook output and exit codes are ignored."*
   So no hook can tell Claude to continue. The normal trick of a `Stop` hook returning
   `{"decision":"block"}` does not apply, because `Stop` does not fire on an API error.
2. The hook receives JSON on stdin with `error` (one of `rate_limit`, `overloaded`,
   `authentication_failed`, `billing_error`, `invalid_request`, `model_not_found`,
   `server_error`, `max_output_tokens`, `unknown`, ...), `session_id`, `last_assistant_message`.
3. The setting `autoContinueAtUsageLimit` exists but only covers **usage limits**, not network errors.
4. **So the only way to resume is to type `continue` into the terminal.** On Wayland,
   `xdotool` cannot do that. **tmux** can: `tmux send-keys -t <pane>` types into a specific pane,
   and every program started inside tmux gets the env var `TMUX_PANE`, so the hook knows its own pane.

## 3. The algorithm

```
Claude turn ends with an API error
        │
        ▼
StopFailure hook runs (auto-continue-on-api-error.sh), JSON on stdin
        │
        ├─ log "<time> err=<code> pane=<pane>"  →  $XDG_RUNTIME_DIR/claude-autocontinue.log
        │
        ├─ error not in {unknown, server_error, overloaded}?  → exit (auth, billing,
        │     rate limits and bad requests don't fix themselves; retrying would just loop)
        │
        ├─ already 5 auto-continues for this session in the last 15 min?
        │     → desktop notification "gave up", exit            (loop guard)
        │
        ├─ not running inside tmux (no TMUX_PANE)?
        │     → desktop notification "type continue", exit       (graceful fallback)
        │
        └─ start a detached background job and return at once (hooks have a timeout):
              wait 5s, 10s, 20s, 40s, 60s, 60s, ... (up to 60 checks)
              each time: is https://api.anthropic.com reachable?
                yes → wait 2s, tmux send-keys "continue" + Enter into TMUX_PANE, done
```

The per-session counter is a file `$XDG_RUNTIME_DIR/claude-autocontinue-<session_id>` holding one
Unix timestamp per attempt. Timestamps older than the 15-minute window are dropped on every run.

## 4. Making sure Claude actually runs inside tmux

The hook only helps when Claude was started inside tmux. Every launcher does that:

| Launcher | File |
|---|---|
| `iclaude` / `iClaude` / `ic` / `infinityclaude` (terminal; same arguments as `claude`) | `~/.local/bin/iclaude` (the other three are symlinks to it) |
| Dock icon "Claude Code" | `~/.local/share/applications/claude-terminal.desktop` |
| Zarathustra Hub "resume" / "new chat" | `~/Projects/Zarathustra/kernel/tools/hub/index.py`, function `_in_tmux` |

Every launcher uses the same tmux command:

```
env -u TMUX tmux new-session -c <folder> -- <claude command> ";" set-option destroy-unattached on
```

- **`destroy-unattached on`** is essential. Without it, closing the terminal tab only closes the
  window onto tmux. Claude keeps running in a detached session. The Hub then sees the live
  process (via `~/.claude/sessions/*.json` and its pid) and refuses to resume it with
  *"Already open in a terminal: opening it twice would corrupt the session"*. With it, closing
  the tab ends the session and Claude, just like before tmux.
- **`env -u TMUX`** stops tmux from refusing to start ("sessions should be nested") when
  launched from inside another tmux session.
- **`";"` as a separate argument** is tmux's command separator, so `set-option` applies to the
  session that `new-session` just created.
- `iclaude` runs plain `claude` if it is already inside tmux or tmux is missing.

## 5. Rebuilding on a new system

Follow **`NEW-OS-SETUP.md`** in this folder. It is a self-contained runbook with the full source
of every file, the exact commands, and the tests. Give it to Claude on the new system
("follow ~/.../NEW-OS-SETUP.md"). The source code lives only there, so the two files can't drift apart.

**Files involved:**
- `~/.claude/hooks/auto-continue-on-api-error.sh`: the hook
- `~/.claude/settings.json`: `hooks.StopFailure` registration
- `~/.local/bin/iclaude`, plus the symlinks `iClaude`, `ic`, `infinityclaude`
- `~/.local/share/applications/claude-terminal.desktop`: the dock icon
- `~/Projects/Zarathustra/kernel/tools/hub/index.py`: `_in_tmux()`, with tests in `test_index.py`

## 6. Testing and troubleshooting

```bash
# Is the hook firing, and with which error code?
tail $XDG_RUNTIME_DIR/claude-autocontinue.log

# Safe dry run: a non-transient error exits at once, no keystrokes
echo '{"error":"invalid_request","session_id":"t"}' | ~/.claude/hooks/auto-continue-on-api-error.sh

# Full test on a throwaway pane (the pane ends up showing "continue" after about 7s)
tmux new-session -d -s actest cat; P=$(tmux list-panes -t actest -F '#{pane_id}')
echo '{"error":"unknown","session_id":"selftest"}' | TMUX_PANE=$P ~/.claude/hooks/auto-continue-on-api-error.sh
sleep 10; tmux capture-pane -p -t "$P"; tmux kill-session -t actest
rm -f $XDG_RUNTIME_DIR/claude-autocontinue-selftest

# Leftover background sessions (should be none after closing tabs)
tmux ls

# After a Claude Code update: are the facts in §2 still true?
B=$(readlink -f ~/.local/bin/claude)
grep -ao 'Fires instead of Stop when an API error[^"]*' "$B"
grep -ao 'Connection lost mid-response[^`]*' "$B" | head -1
```

- **Hook never fires on a connection loss:** the error code may be one outside the list. Check
  the log, then add that code to the `case` line.
- **"Already open in a terminal" in the Hub:** a session is still running without a window. Run
  `tmux ls`, then `tmux attach -t <n>` to get it back, or `tmux kill-session -t <n>` to end it.
- **Mouse wheel doesn't scroll inside tmux:** use `Ctrl+b [`, then the arrow keys, then `q`.
  Or put `set -g mouse on` in `~/.tmux.conf`; selecting text then needs Shift held.
- **Text you had half-typed:** if you're typing when the hook fires, `continue` is added to the
  end of your text.
