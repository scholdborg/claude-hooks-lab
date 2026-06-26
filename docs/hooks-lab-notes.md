# Hooks Lab Notes

## The three hooks

Hooks are registered in `.claude/settings.local.json` (git-ignored, local only).
The shell scripts themselves live in `.claude/hooks/` and are committed.

| Hook | Event | Script |
|------|-------|--------|
| mission-briefing | `SessionStart` | `.claude/hooks/mission-briefing.sh` |
| guard-dog | `PreToolUse` (Bash) | `.claude/hooks/guard-dog.sh` |
| task-complete | `Stop` | `.claude/hooks/task-complete.sh` |

---

## Lifecycle events

- **SessionStart** fires once when Claude Code opens a project session.
- **PreToolUse** fires before every tool call; a `matcher` narrows it to `Bash`
  only. Exiting with code 2 blocks the tool call entirely.
- **Stop** fires after Claude finishes each response. Marked `async: true` so
  it does not delay the session.

---

## Why I chose them

- **mission-briefing**: orientation at session open is genuinely useful and
  `SessionStart` is the cleanest place for it — no stdin parsing needed, just
  read local files and git state.
- **guard-dog**: `PreToolUse` with exit-2 is the only hook that can actually
  stop an action before it happens. Destructive Bash commands are an obvious
  and safe use case to demonstrate this power.
- **task-complete**: `Stop` is async-friendly and the native macOS notification
  makes it immediately tangible — you can walk away and know when Claude is done.

---

## Verified with `/hooks`

Run `/hooks` inside a Claude Code session in this project. All three hooks
should appear under their event names with the correct script paths and types.

---

## What could fail and how to debug it

**Scripts are not executable.**
Hooks silently skip if the script cannot be run. Fix with:

```bash
chmod +x .claude/hooks/*.sh
```

**`${CLAUDE_PROJECT_DIR}` is not set.**
If `CLAUDE_PROJECT_DIR` is empty the scripts fall back to `$(pwd)`, which works
as long as you open Claude Code from the project root. Verify with:

```bash
echo $CLAUDE_PROJECT_DIR
```

**`python3` not found (guard-dog).**
The guard-dog script uses `python3` to parse JSON from stdin. On some minimal
systems it may not be in `PATH`. Replace with `jq` if available:

```bash
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // ""')
```

**The Stop hook notification does not appear.**
`osascript` requires notification permissions granted to Terminal (or your IDE)
in System Settings → Notifications. The script uses `|| true` so this never
fails the hook — it just silently skips the notification.
