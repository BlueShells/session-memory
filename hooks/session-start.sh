#!/usr/bin/env bash
# session-memory: SessionStart hook
# Injects global memory (index + recent session summaries) into every new session.
# This makes facts and recent work available regardless of which directory or
# session the user opens.

MEMORY_DIR="${SESSION_MEMORY_DIR:-$HOME/.claude/memory}"
MAX_SESSIONS="${SESSION_MEMORY_MAX_INJECT:-3}"   # how many recent sessions to inject

[[ -d "$MEMORY_DIR" ]] || exit 0

CONTEXT=""

# ── Global index (stable facts: RPC URLs, Chain IDs, preferences, etc.) ──────
if [[ -f "$MEMORY_DIR/index.md" && -s "$MEMORY_DIR/index.md" ]]; then
  CONTEXT+="$(cat "$MEMORY_DIR/index.md")"$'\n\n'
fi

# ── Recent session summaries ──────────────────────────────────────────────────
SESSION_FILES=$(ls -t "$MEMORY_DIR/sessions/"*.md 2>/dev/null | head -"$MAX_SESSIONS")
if [[ -n "$SESSION_FILES" ]]; then
  CONTEXT+="## Recent Sessions"$'\n\n'
  while IFS= read -r f; do
    [[ -f "$f" && -s "$f" ]] || continue
    CONTEXT+="### $(basename "$f" .md)"$'\n'
    CONTEXT+="$(cat "$f")"$'\n\n'
  done <<< "$SESSION_FILES"
fi

[[ -z "$(echo "$CONTEXT" | tr -d '[:space:]')" ]] && exit 0

jq -n --arg ctx "$CONTEXT" '{
  "hookSpecificOutput": {
    "hookEventName": "SessionStart",
    "additionalContext": $ctx
  }
}'
