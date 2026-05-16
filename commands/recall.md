---
allowed-tools: Bash(grep -ri:*), Bash(ls:*), Bash(cat:*), Read
description: Search global memory for facts or context from past sessions
---

## Context

- Memory index: !`cat ~/.claude/memory/index.md 2>/dev/null || echo "(no global memory yet — use /remember to start saving facts)"`
- Fact files: !`ls ~/.claude/memory/facts/ 2>/dev/null || echo "(none)"`
- Recent sessions: !`ls -t ~/.claude/memory/sessions/*.md 2>/dev/null | head -5 || echo "(none)"`

## Your task

Search global memory for what the user is asking about.

1. **Scan the index** for direct topic matches
2. **Search fact files**: `grep -ri "<topic>" ~/.claude/memory/facts/`
3. **Search session summaries** if not found in facts: `grep -rl "<topic>" ~/.claude/memory/sessions/ | head -3`
4. **Read** the relevant file sections and present findings clearly

If nothing is found:
- Say so clearly
- Suggest using `/remember` to save it now so it's available next time
- If the user seems to be reconstructing lost context, offer to help save it immediately
