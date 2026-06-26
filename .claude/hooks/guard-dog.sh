#!/usr/bin/env bash
# PreToolUse(Bash) — blocks risky commands before they run

INPUT=$(cat)

COMMAND=$(python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(data.get('tool_input', {}).get('command', ''))
except Exception:
    print('')
" <<< "$INPUT" 2>/dev/null)

[ -z "$COMMAND" ] && exit 0

block() {
    local reason="$1"
    printf '\n🐶 Guard dog blocked this command.\n\n' >&2
    printf 'Reason:\nThis command looks destructive or risky.\n\n' >&2
    printf 'Blocked command:\n%s\n\n' "$COMMAND" >&2
    exit 2
}

echo "$COMMAND" | grep -qE 'rm\s+-rf|rm\s+-fr' \
    && block "rm -rf"
echo "$COMMAND" | grep -qE '(^|;|&&|\|)\s*rm\s+(-[a-zA-Z]*r[a-zA-Z]*f|-[a-zA-Z]*f[a-zA-Z]*r|--recursive.*--force|--force.*--recursive)' \
    && block "rm -rf (flag variant)"
echo "$COMMAND" | grep -qE 'git\s+push\s+.*(--force|-f)(\s|$)' \
    && block "git push --force"
echo "$COMMAND" | grep -qE 'gh\s+repo\s+delete' \
    && block "gh repo delete"
echo "$COMMAND" | grep -qE 'git\s+reset\s+--hard' \
    && block "git reset --hard"
echo "$COMMAND" | grep -qE 'sudo\s+rm' \
    && block "sudo rm"
echo "$COMMAND" | grep -qE 'chmod\s+(-R\s+777|777\s+-R)' \
    && block "chmod -R 777"

exit 0
