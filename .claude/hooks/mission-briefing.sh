#!/usr/bin/env bash
# SessionStart — prints project briefing from local git state only

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"

echo ""
echo "🚀 Mission Control Briefing"
echo ""

PROJECT_NAME=$(basename "$PROJECT_DIR")
echo "Project: $PROJECT_NAME"

if git -C "$PROJECT_DIR" rev-parse --git-dir > /dev/null 2>&1; then
    BRANCH=$(git -C "$PROJECT_DIR" branch --show-current 2>/dev/null || echo "detached")
    echo "Branch:  $BRANCH"

    if git -C "$PROJECT_DIR" diff-index --quiet HEAD -- 2>/dev/null; then
        echo "Git status: clean"
    else
        echo "Git status: uncommitted changes"
    fi

    COMMIT=$(git -C "$PROJECT_DIR" log -1 --format="%h %s" 2>/dev/null)
    [ -n "$COMMIT" ] && echo "Latest commit: $COMMIT"
else
    echo "Branch:  (not a git repo)"
    echo "Git status: (not a git repo)"
fi

HOOK_COUNT=$(find "$PROJECT_DIR/.claude/hooks" -name "*.sh" 2>/dev/null | wc -l | tr -d ' ')
echo "Hook scripts: $HOOK_COUNT found"

if [ -f "$PROJECT_DIR/.claude/settings.json" ]; then
    echo "Settings: .claude/settings.json found"
    SETTINGS_OK=true
else
    echo "Settings: .claude/settings.json not found"
    SETTINGS_OK=false
fi

if [ "$SETTINGS_OK" = true ] && [ "$HOOK_COUNT" -gt 0 ]; then
    echo "Status: ready for hooks lab"
else
    echo "Status: setup incomplete"
fi

echo ""
exit 0
