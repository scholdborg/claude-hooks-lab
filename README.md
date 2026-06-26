# claude-hooks-lab

A hands-on lab for experimenting with [Claude Code hooks](https://docs.anthropic.com/en/docs/claude-code/hooks).

Hooks run shell commands at specific lifecycle events. This project ships three
hooks wired up in `.claude/settings.local.json` — project-scoped and git-ignored
so they stay local to your machine and are never pushed.

---

## Hooks

### 1. mission-briefing — `SessionStart`

| Field  | Value |
|--------|-------|
| Event  | `SessionStart` |
| Scope  | project (`.claude/settings.local.json`, git-ignored) |
| Script | `.claude/hooks/mission-briefing.sh` |

Prints a "Mission Control Briefing" every time a Claude Code session opens in
this project: branch, git status, latest commit, hook count, and a ready/incomplete
status line. Reads only local deterministic state — no network calls.

**Why useful:** gives instant orientation without typing `git status` manually.

---

### 2. guard-dog — `PreToolUse` (Bash)

| Field   | Value |
|---------|-------|
| Event   | `PreToolUse` |
| Matcher | `Bash` |
| Scope   | project (`.claude/settings.local.json`, git-ignored) |
| Script  | `.claude/hooks/guard-dog.sh` |

Inspects every Bash command before it runs. Exits with code 2 (blocking) if the
command matches a risky pattern:

- `rm -rf`
- `git push --force`
- `gh repo delete`
- `git reset --hard`
- `sudo rm`
- `chmod -R 777`

**Why useful:** acts as a last line of defence against accidental destructive
commands during an interactive session.

---

### 3. task-complete — `Stop`

| Field  | Value |
|--------|-------|
| Event  | `Stop` |
| Scope  | project (`.claude/settings.local.json`, git-ignored) |
| Script | `.claude/hooks/task-complete.sh` |

Fires (asynchronously) every time Claude finishes responding. Prints a short
completion summary with current git status and a tip to run `/hooks`. On macOS
it also shows a native notification via `osascript`.

**Why useful:** provides a clear "done" signal so you know when to look back at
the terminal, even if your focus is elsewhere.

---

## Verify with `/hooks`

Open a Claude Code session in this project and run:

```
/hooks
```

You should see all three hooks listed under their respective events.

---

## Test each hook deliberately

### mission-briefing
Close and reopen a Claude Code session in this directory. The briefing prints
automatically on `SessionStart`.

You can also run the script directly to preview its output:

```bash
CLAUDE_PROJECT_DIR=$(pwd) .claude/hooks/mission-briefing.sh
```

### guard-dog
Ask Claude to run a blocked command:

> Run this shell command: `git reset --hard HEAD~1`

Claude Code will show the guard-dog block message and refuse to execute it.

You can also test it directly:

```bash
echo '{"tool_input":{"command":"git reset --hard HEAD~1"}}' | .claude/hooks/guard-dog.sh
```

### task-complete
Ask Claude any simple question and wait for it to finish responding. The
completion banner prints and a macOS notification appears.

You can also run it directly:

```bash
CLAUDE_PROJECT_DIR=$(pwd) .claude/hooks/task-complete.sh
```
