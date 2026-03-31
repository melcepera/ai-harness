# ai-harness

**One command to install the best AI development tooling into any project.**

Combines three systems into a unified installer:
- **ai-first-template** — orchestrator, quality gates, .ai/ source of truth, sync to 5 tools
- **everything-claude-code** — 135 skills, 32 agents, 60 commands, 14 language rule sets
- **ruflo** — multi-agent swarm orchestration, vector memory, hive-mind coordination

## Quick Start

```bash
# Install into current project (L2 = developer tier, default)
~/Downloads/ai-harness/harness.sh install .

# Or with alias (add to ~/.zshrc):
alias harness=~/Downloads/ai-harness/harness.sh
harness install .
```

## Tiers

| Tier | Name | What you get |
|------|------|-------------|
| **L1** | Quick Start | CLAUDE.md + .ai/config + sync to Claude/Cursor/Codex/Gemini/Aider |
| **L2** | Developer | + rules, skills for your language, hooks, quality gates |
| **L3** | Orchestration | + bash multi-model orchestrator, instincts, FSM |
| **L4** | Full Harness | + all 32 ECC agents, CI workflows, linters |
| **L5** | Swarm | + Ruflo multi-agent, vector memory, MCP integration |

## Commands

```bash
harness install [--tier L1..L5] [path]   # Install into project
harness onboard [path]                    # Scan project → recommend → install
harness update                            # Pull upstream updates
harness update --apply [path]             # Re-apply updates to project
harness status [path]                     # Show what's installed
```

## For Existing Projects

```bash
harness onboard ~/my-existing-project
```

This will:
1. Scan your project (language, framework, tests, CI, dependencies)
2. Show scan results and recommend a tier
3. Ask for confirmation
4. Install without overwriting your existing files

## Updating

```bash
# Pull new versions of all three upstreams
harness update

# Apply to your project
harness update --apply ~/my-project
```

## Architecture

```
ai-harness/
├── harness.sh          # Main CLI
├── upstream/           # Git submodules
│   ├── ai-first-template/
│   ├── everything-claude-code/
│   └── ruflo/
├── lib/                # Detection & merge logic
├── manifests/          # Tier & profile definitions
└── overrides/          # Your personal customizations
```

## How It Works

1. **Detect** — scans your project for language, framework, tests, CI
2. **Assemble** — picks the right files from each upstream based on tier
3. **Install** — copies files with no-clobber (never overwrites your changes)
4. **Sync** — generates tool-specific configs from .ai/ source of truth
5. **Track** — saves state to .ai/harness-state.json for updates
