#!/usr/bin/env bash
# session-memory install script

set -euo pipefail

PLUGIN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN_DIR="${SESSION_MEMORY_BIN:-$HOME/.local/bin}"
MEMORY_DIR="${SESSION_MEMORY_DIR:-$HOME/.claude/memory}"

echo "session-memory installer"
echo "Plugin dir : $PLUGIN_DIR"
echo "Bin dir    : $BIN_DIR"
echo "Memory dir : $MEMORY_DIR"
echo ""

# ── Install binaries ──────────────────────────────────────────────────────────
mkdir -p "$BIN_DIR"
cp "$PLUGIN_DIR/bin/session-memory"           "$BIN_DIR/session-memory"
cp "$PLUGIN_DIR/hooks/session-start.sh"       "$BIN_DIR/session-memory-start"
cp "$PLUGIN_DIR/hooks/post-compact.sh"        "$BIN_DIR/session-memory-compact"
cp "$PLUGIN_DIR/hooks/session-stop.sh"        "$BIN_DIR/session-memory-stop"
chmod +x "$BIN_DIR/session-memory" \
         "$BIN_DIR/session-memory-start" \
         "$BIN_DIR/session-memory-compact" \
         "$BIN_DIR/session-memory-stop"
echo "✅ Binaries installed to $BIN_DIR"

if ! echo "$PATH" | tr ':' '\n' | grep -qxF "$BIN_DIR"; then
  echo "⚠️  $BIN_DIR is not in PATH. Add to your shell profile:"
  echo "   export PATH=\"$BIN_DIR:\$PATH\""
fi

# ── Initialize memory directory ───────────────────────────────────────────────
mkdir -p "$MEMORY_DIR/facts" "$MEMORY_DIR/sessions"
if [[ ! -f "$MEMORY_DIR/index.md" ]]; then
  cat > "$MEMORY_DIR/index.md" << 'EOF'
# Global Memory Index

Injected into every Claude Code session on this machine.
Keep under 100 lines. Use /remember to add, /recall to search.

## Facts
<!-- Added automatically by /remember -->

EOF
  echo "✅ Memory initialized: $MEMORY_DIR"
else
  echo "✅ Memory dir exists: $MEMORY_DIR"
fi

# ── Hook configuration ────────────────────────────────────────────────────────
CLAUDE_SETTINGS="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/settings.json"
echo ""
echo "Add these hooks to $CLAUDE_SETTINGS:"
echo ""
cat << HOOKCONF
  "hooks": {
    "SessionStart": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "bash $BIN_DIR/session-memory-start",
            "timeout": 5
          }
        ]
      }
    ],
    "PostCompact": [
      {
        "matcher": "auto",
        "hooks": [
          {
            "type": "command",
            "command": "bash $BIN_DIR/session-memory-compact",
            "timeout": 5
          }
        ]
      }
    ],
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "bash $BIN_DIR/session-memory-stop",
            "timeout": 5
          }
        ]
      }
    ]
  }
HOOKCONF

echo ""
echo "Installation complete."
echo "Run 'session-memory init' if the memory directory needs re-initialization."
echo "Run 'session-memory status' to verify."
