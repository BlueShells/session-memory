# session-memory

A Claude Code plugin that gives Claude persistent memory across all sessions on your machine.

**Switch sessions, close windows, let long conversations get compacted — Claude remembers.**

---

## The problem

Claude Code's context is session-scoped. When you:
- Open a new session or switch to a different project
- Let a long conversation get auto-compacted
- Close and reopen Claude Code

…Claude forgets everything. You have to re-explain your RPC endpoints, cluster names, what you did yesterday, and what's still in progress.

## How it works

Three triggers capture context automatically:

| Trigger | When | What it saves |
|---|---|---|
| `SessionStart` | Every new session opens | Injects `~/.claude/memory/index.md` + recent session summaries into Claude's context |
| `PostCompact` | Long conversation gets compressed | Saves the compaction summary to `sessions/YYYY-MM-DD.md` before details are lost |
| `Stop` | Session closes | Writes timestamp metadata, reminds you to run `/remember` |

Plus two skills:

- **`/remember`** — Save any fact explicitly: RPC URLs, Chain IDs, decisions, ongoing tasks
- **`/recall`** — Search all memory by topic

---

## Memory structure

```
~/.claude/memory/
├── index.md          ← Injected into EVERY session (keep under 100 lines)
├── facts/            ← Stable facts, organized by category
│   ├── technical.md  ← RPC URLs, Chain IDs, endpoints, credentials
│   ├── projects.md   ← Project descriptions, repo paths, PR history
│   ├── team.md       ← Team members, contacts, responsibilities
│   └── preferences.md← Working style, tool preferences
└── sessions/         ← Auto-written session summaries
    ├── 2026-05-15.md
    └── 2026-05-16.md
```

`index.md` is the most important file — it's short and injected at every `SessionStart`. Put your most frequently-needed facts here. Use `/remember` to maintain it.

---

## Installation

### Option 1: From source (recommended)

```bash
git clone https://github.com/BlueShells/session-memory
cd session-memory
bash setup/install.sh
```

The install script:
- Copies hook scripts to `~/.local/bin/`
- Initializes `~/.claude/memory/` with an empty index
- Prints the exact hook config to add to `~/.claude/settings.json`

Then add the printed hooks to `~/.claude/settings.json`:

```json
{
  "hooks": {
    "SessionStart": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "bash ~/.local/bin/session-memory-start",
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
            "command": "bash ~/.local/bin/session-memory-compact",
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
            "command": "bash ~/.local/bin/session-memory-stop",
            "timeout": 5
          }
        ]
      }
    ]
  }
}
```

### Option 2: As a Claude Code plugin

Add to `~/.claude/settings.json`:

```json
{
  "extraKnownMarketplaces": {
    "session-memory": {
      "source": {
        "source": "github",
        "repo": "BlueShells/session-memory"
      }
    }
  },
  "enabledPlugins": {
    "session-memory@session-memory": true
  }
}
```

Restart Claude Code to download. Then add the hooks pointing to the installed path:

```bash
# Find the installed version path
ls ~/.claude/plugins/cache/session-memory/session-memory/
```

---

## Usage

### Save a fact

```
/remember The devnet3 RPC is https://devnet3-rpc.qa4.gomantle.org, Chain ID 1337902
```

Claude writes it to the appropriate `facts/` file and updates `index.md`.

### Search memory

```
/recall devnet3
/recall what did we do yesterday
/recall RPC endpoints
```

### CLI management

```bash
session-memory status          # Show stats and index preview
session-memory list            # List all sessions and fact files
session-memory show today      # Show today's session file
session-memory show index      # Show the full index
session-memory search <query>  # Search all memory files
session-memory clear-sessions  # Delete all session summaries
```

---

## Migrating existing memory

If you have existing memory files in Claude Code's project-scoped memory (`~/.claude/projects/*/memory/`), copy them into `~/.claude/memory/facts/`:

```bash
cp ~/.claude/projects/*/memory/*.md ~/.claude/memory/facts/
```

Then update `~/.claude/memory/index.md` to add pointers to the copied files.

---

## Tips

- **Keep `index.md` short** — it's injected at every session. Under 100 lines is ideal. Use it as a table of contents, not a dump of everything.
- **Use `/remember` after important decisions** — don't rely on compaction to capture everything.
- **Session summaries accumulate** — only the last 3 are injected by default. Old ones are still searchable via `/recall`.
- **Works alongside project-level CLAUDE.md** — project-specific rules go in CLAUDE.md, cross-project facts go in `~/.claude/memory/`.

---

## Environment variables

| Variable | Default | Description |
|---|---|---|
| `SESSION_MEMORY_DIR` | `~/.claude/memory` | Memory root directory |
| `SESSION_MEMORY_MAX_INJECT` | `3` | Number of recent sessions to inject at startup |
| `SESSION_MEMORY_BIN` | `~/.local/bin` | Binary installation directory |
