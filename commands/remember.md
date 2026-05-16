---
allowed-tools: Write, Read, Bash(ls ~/.claude/memory:*), Bash(date:*), Bash(mkdir -p:*)
description: Save an important fact to global memory so it's available in all future sessions
---

## Context

- Current memory index: !`cat ~/.claude/memory/index.md 2>/dev/null || echo "(empty — no memory yet)"`
- Existing fact files: !`ls ~/.claude/memory/facts/ 2>/dev/null || echo "(none)"`
- Today: !`date '+%Y-%m-%d %H:%M'`

## Your task

Save the information the user wants to remember to global memory at `~/.claude/memory/`.

**Step 1 — Choose the right file:**

| Category | File | Use for |
|---|---|---|
| Technical | `~/.claude/memory/facts/technical.md` | RPC URLs, Chain IDs, endpoints, credentials, configs |
| Projects | `~/.claude/memory/facts/projects.md` | Project descriptions, repo paths, recent PR history |
| Team | `~/.claude/memory/facts/team.md` | Team members, contacts, responsibilities |
| Preferences | `~/.claude/memory/facts/preferences.md` | Working style, tool preferences, conventions |
| Other | `~/.claude/memory/facts/other.md` | Anything else |

**Step 2 — Write the fact:**

Read the existing file first, then append using this format:
```
### [Topic] — [YYYY-MM-DD]
[The fact, completely self-contained. Must make sense without any conversation context.]
```

**Step 3 — Update the index:**

Read `~/.claude/memory/index.md`, then add or update a one-line pointer:
```
- [Topic](facts/technical.md) — one-sentence description
```
Keep the index under 100 lines. If it's getting long, consolidate similar entries.

**Step 4 — Confirm:**

Tell the user what was saved, to which file, and how it will appear in future sessions.
