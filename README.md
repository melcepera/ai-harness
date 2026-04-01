# ai-harness

**One command to install the best AI development tooling into any project.**

Combines 7 upstream repos into a unified installer. No conflicts, no dead code.

### Active sources (files installed)
| Source | Stars | What you get |
|--------|-------|-------------|
| **ai-first-template** (ours) | — | 24 skills, 12 agents, orchestrator, 24 hooks, sync to 5 tools |
| **everything-claude-code** | 116K | 39 language rules (8 langs), 3 commands, guardrails |
| **ruflo** | — | Swarm agents (L5 only, experimental) |

### Reference sources (methodology, Claude reads for context)
| Source | Stars | What it teaches Claude |
|--------|-------|----------------------|
| **superpowers** | 127K | TDD Iron Laws, writing-plans, two-stage review |
| **get-shit-done** | 44K | Wave execution, dependency-aware planning |
| **gstack** | 55K | Cross-model review, QA, ship, browser testing |
| **claude-code-best-practice** | — | Settings spec, hooks guide (shaped our templates) |

## Quick Start

```bash
# Add alias (one-time)
echo 'alias harness=~/Downloads/ai-harness/harness.sh' >> ~/.zshrc && source ~/.zshrc

# Install into any project
cd ~/my-project
harness install .
```

**What you get:** CLAUDE.md (filled, no placeholders), constitution.md (Iron Laws + quality gates), settings.json (permissions + 24 hooks), .mcp.json (fetch + Context7 for API docs), 24 skills, 39 language rules, 12 agents — synced to Claude, Cursor, Codex, Gemini, Aider.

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
├── upstream/               # Git submodules (7 repos)
│   ├── ai-first-template/  # Active: structure, skills, hooks, orchestrator
│   ├── everything-claude-code/  # Active: 39 language rules, 3 commands (116K stars)
│   ├── ruflo/              # Active: swarm agents (L5 only)
│   ├── superpowers/        # Reference: TDD, writing-plans (127K stars)
│   ├── get-shit-done/      # Reference: wave execution (44K stars)
│   ├── gstack/             # Reference: cross-model review (55K stars)
│   └── claude-code-best-practice/  # Reference: settings guide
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

Each repo provides **different things at different layers**:

```
.claude/skills/    ← ONLY from ai-first-template (24 skills, no duplicates)
.claude/rules/     ← ONLY from ECC (39 language rules, 8 languages)
.claude/agents/    ← ONLY from ai-first-template (12 agents)
.claude/settings/  ← ONLY from our template (protected from overwrites)
.ai/reference/     ← superpowers + gstack + GSD (methodology, read-only)
hooks/             ← ONLY from ai-first-template (25 bash hooks)
```

**Key design:** superpowers, gstack, and GSD are installed as **reference material** in `.ai/reference/`, not as competing skills. Claude reads them for methodology (how to do TDD, how to write plans) but you always invoke our 24 skills (19 workflow + 5 knowledge). Zero conflicts.

Install uses **no-clobber** (`cp -n`) — your existing files are never overwritten.
Settings.json is **protected** — backed up before sync, restored after.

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
│   ├── contexts/              ← Dev, review, plan contexts
│   └── reference/             ← Methodology from top repos (L2+)
│       ├── superpowers/       ← TDD, writing-plans, review
│       ├── get-shit-done/     ← Wave execution, planning (L4+)
│       └── gstack/            ← Cross-model review, QA (L4+)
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
