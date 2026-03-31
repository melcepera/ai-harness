# ai-harness

**One command to install the best AI development tooling into any project.**

Combines best practices from 11+ repos into a unified installer:

| Source | Stars | What we take |
|--------|-------|-------------|
| **ai-first-template** (ours) | — | Orchestrator, .ai/ source of truth, sync to 5 tools, quality gates |
| **everything-claude-code** | 116K | 135 skills, 32 agents, 60 commands, 14 language rule sets |
| **superpowers** | 127K | Iron Laws (TDD), writing-plans, two-stage review |
| **claude-code-best-practice** | — | Settings spec, hooks guide, MCP config, Boris tips |
| **ruflo** | — | Swarm agents, MCP tools (experimental, L5 only) |
| Ideas from | — | Spec Kit (constitution), gstack (cross-model), GSD (wave execution), BMAD (adaptive planning) |

## Quick Start

```bash
# Add alias (one-time)
echo 'alias harness=~/Downloads/ai-harness/harness.sh' >> ~/.zshrc && source ~/.zshrc

# Install into any project
cd ~/my-project
harness install .
```

**What you get:** CLAUDE.md (filled, no placeholders), constitution.md (Iron Laws + quality gates), settings.json (permissions + hooks), .mcp.json, skills, rules, hooks — synced to Claude, Cursor, Codex, Gemini, Aider.

## Tiers

| Tier | Name | What you get | Files |
|------|------|-------------|-------|
| **L1** | Quick Start | CLAUDE.md + constitution + sync to all 5 tools | ~15 |
| **L2** | Developer (default) | + settings.json, rules, skills, hooks, .mcp.json | ~50 |
| **L3** | Orchestration | + bash orchestrator (Opus→Sonnet→Haiku), instincts | ~80 |
| **L4** | Full Harness | + 32 ECC agents, CI workflows, linters, agent-shield | ~160 |
| **L5** | Swarm | + Ruflo swarm agents, MCP tools (experimental) | ~200+ |

```bash
harness install .                    # L2 default
harness install --tier L3 .          # With orchestrator
harness install --tier L1 .          # Minimal
harness onboard ~/existing-project   # Scan → recommend → install
```

## Commands

```bash
harness install [--tier L1..L5] [path]   # Install into project
harness onboard [path]                    # Scan + recommend + install
harness update                            # Pull upstream updates
harness update --apply [path]             # Re-apply to project
harness status [path]                     # Show what's installed
```

## Architecture

```
ai-harness/
├── harness.sh              # Main CLI
├── templates/              # Template files (filled during install)
│   ├── CLAUDE.md.tmpl      # → CLAUDE.md (no placeholders)
│   ├── settings.json.tmpl  # → .claude/settings.json (full permissions)
│   ├── constitution.md.tmpl# → .ai/constitution.md (Iron Laws)
│   └── mcp.json.tmpl       # → .mcp.json
├── upstream/               # Git submodules (5 repos)
│   ├── ai-first-template/  # Our template
│   ├── everything-claude-code/  # ECC (116K stars)
│   ├── superpowers/        # Iron Laws + TDD (127K stars)
│   ├── claude-code-best-practice/  # Reference guide
│   └── ruflo/              # Swarm (experimental)
├── lib/
│   └── detect.sh           # Project scanner
├── manifests/
│   ├── tiers.json          # What gets installed per tier
│   └── profiles.json       # web, api, mobile, data presets
├── overrides/              # Your personal customizations
└── docs/
    └── USER-GUIDE.md       # Complete usage guide
```

## How Repos Don't Conflict

Each upstream provides **different things** — they don't overlap:

```
ai-first-template  →  Structure (.ai/, scripts/, hooks/, sync engine)
ECC                →  Content (skills, agents, rules by language)
superpowers        →  Methodology (Iron Laws, TDD, plan format)
best-practice      →  Reference (settings spec, hook guide, tips)
ruflo              →  Experimental (swarm agents, L5 only)
```

**Priority when files overlap:** ai-first-template > ECC > superpowers > ruflo

Install uses **no-clobber** (`cp -n`) — your existing files are never overwritten.

## Install Flow

```
harness install .
    │
    ├── 1. DETECT     Scan project (language, framework, tests, CI, DB)
    ├── 2. GENERATE   Fill templates → CLAUDE.md, settings.json, constitution.md, .mcp.json
    ├── 3. COPY       Tier files from upstreams (no-clobber)
    ├── 4. SYNC       Generate configs for all 5 tools
    ├── 5. VERIFY     Check no {{placeholders}} remain
    └── 6. STATE      Save .ai/harness-state.json
```

## What Goes in Your Project (L2 default)

```
YOUR PROJECT/
├── CLAUDE.md                  ← Entry point (filled with your stack)
├── .mcp.json                  ← MCP servers
├── .ai/
│   ├── config.yaml            ← Source of truth
│   ├── constitution.md        ← Iron Laws + quality gates
│   ├── identity.json          ← Detected project info
│   ├── harness-state.json     ← Install tracking
│   ├── rules/                 ← Quality, security, commit rules
│   ├── skills/                ← Skill definitions (YAML)
│   └── contexts/              ← Dev, review, plan contexts
├── .claude/
│   ├── settings.json          ← Permissions + hooks + model
│   ├── rules/                 ← Language-specific (from ECC)
│   ├── skills/                ← Skills in Claude format
│   └── agents/                ← Specialized agents
├── hooks/                     ← Runtime safety hooks
│   ├── pre-tool-use/          ← Block dangerous ops
│   ├── post-tool-use/         ← Auto-checks
│   ├── stop/                  ← Session persistence
│   └── run-with-flags.sh      ← Profile-gated dispatcher
├── .cursorrules               ← Synced for Cursor
├── .codex/AGENTS.md           ← Synced for Codex
├── .gemini/GEMINI.md          ← Synced for Gemini
└── .aider/CONVENTIONS.md      ← Synced for Aider
```

## Updating

```bash
harness update              # Pull new versions of all 5 upstreams
harness update --apply .    # Re-apply to your project (no-clobber)
```

## Full Documentation

See [docs/USER-GUIDE.md](docs/USER-GUIDE.md) for:
- All 19+ skills and when to use each
- Iron Laws explanation
- Scale-adaptive planning (bug fix vs large feature)
- Parallel work with agent teams
- Troubleshooting
