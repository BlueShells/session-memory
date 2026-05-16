#!/usr/bin/env bash
# session-memory: PostCompact hook
# Fires after Claude Code compacts a long conversation.
# Saves the compaction summary to global memory so it survives session switches.
# This is the most important hook — it catches context loss mid-conversation.

MEMORY_DIR="${SESSION_MEMORY_DIR:-$HOME/.claude/memory}"
SESSIONS_DIR="$MEMORY_DIR/sessions"

INPUT=$(cat)

# Extract summary — PostCompact passes it in the summary field
SUMMARY=$(echo "$INPUT" | jq -r '.summary // empty' 2>/dev/null || true)
[[ -z "$SUMMARY" ]] && exit 0

mkdir -p "$SESSIONS_DIR"

DATE=$(date '+%Y-%m-%d')
TIME=$(date '+%H:%M:%S')
WORKDIR=$(pwd)
SESSION_FILE="$SESSIONS_DIR/${DATE}.md"

# Append to today's session file (multiple compactions in one day accumulate)
{
  echo "### Compacted at ${TIME} — $(basename "$WORKDIR")"
  echo ""
  echo "$SUMMARY"
  echo ""
  echo "---"
  echo ""
} >> "$SESSION_FILE"

# Update index.md "Last active" line
INDEX_FILE="$MEMORY_DIR/index.md"
if [[ -f "$INDEX_FILE" ]]; then
  # Replace existing "Last active" line or append it
  if grep -q "^Last active:" "$INDEX_FILE"; then
    # Use a temp file to avoid in-place sed issues on macOS/Linux
    TMPF=$(mktemp)
    grep -v "^Last active:" "$INDEX_FILE" > "$TMPF"
    echo "Last active: ${DATE} ${TIME} — $(basename "$WORKDIR")" >> "$TMPF"
    mv "$TMPF" "$INDEX_FILE"
  else
    echo "Last active: ${DATE} ${TIME} — $(basename "$WORKDIR")" >> "$INDEX_FILE"
  fi
fi

exit 0
