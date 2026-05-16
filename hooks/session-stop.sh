#!/usr/bin/env bash
# session-memory: Stop hook
# Fires when the Claude Code session ends.
# Writes session metadata and reminds the user to save important facts.

MEMORY_DIR="${SESSION_MEMORY_DIR:-$HOME/.claude/memory}"
SESSIONS_DIR="$MEMORY_DIR/sessions"

mkdir -p "$SESSIONS_DIR"

DATE=$(date '+%Y-%m-%d')
TIME=$(date '+%H:%M:%S')
WORKDIR=$(pwd)
SESSION_FILE="$SESSIONS_DIR/${DATE}.md"

# Write session close metadata
{
  echo "### Session closed at ${TIME} — $(basename "$WORKDIR")"
  echo "Directory: $WORKDIR"
  echo ""
} >> "$SESSION_FILE"

# Update index Last active
INDEX_FILE="$MEMORY_DIR/index.md"
if [[ -f "$INDEX_FILE" ]]; then
  TMPF=$(mktemp)
  grep -v "^Last active:" "$INDEX_FILE" > "$TMPF"
  echo "Last active: ${DATE} ${TIME} — $(basename "$WORKDIR")" >> "$TMPF"
  mv "$TMPF" "$INDEX_FILE"
fi

# Remind user to save facts before closing
jq -n '{
  "systemMessage": "💾 [session-memory] Session closing. Use /remember to save any important facts before you go."
}'
