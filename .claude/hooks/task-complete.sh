#!/usr/bin/env bash
# Stop — prints completion summary; never fails the session

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"

echo ""
echo "🏁 Task complete"
echo ""

if git -C "$PROJECT_DIR" rev-parse --git-dir > /dev/null 2>&1; then
    if git -C "$PROJECT_DIR" diff-index --quiet HEAD -- 2>/dev/null; then
        echo "Git status: clean"
    else
        CHANGED=$(git -C "$PROJECT_DIR" diff --name-only 2>/dev/null | wc -l | tr -d ' ')
        echo "Git status: $CHANGED file(s) with uncommitted changes"
    fi
else
    echo "Git status: (not a git repo)"
fi

echo "Tip: run /hooks to inspect configured hooks."
echo ""

if command -v osascript > /dev/null 2>&1; then
    osascript -e 'display notification "Claude finished responding" with title "🏁 Claude Code" subtitle "Task complete"' 2>/dev/null || true
fi

exit 0
