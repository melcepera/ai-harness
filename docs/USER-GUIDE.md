# ai-harness User Guide

> One command to set up any project for AI-assisted development.

## Quick Start (2 minutes)

```bash
# Add alias to your shell (one-time)
echo 'alias harness=~/Downloads/ai-harness/harness.sh' >> ~/.zshrc
source ~/.zshrc

# Install into any project
cd ~/my-project
harness install .
```

That's it. Your project now has:
- **CLAUDE.md** — filled with your project's stack, commands, and rules
- **constitution.md** — non-negotiable principles (Iron Laws, quality gates)
- **settings.json** — permissions, hooks, safety rules
- **.mcp.json** — MCP servers: web fetching + Context7 (live API docs, prevents hallucinated APIs)
- **Skills** — `/commit`, `/test`, `/plan`, `/review`, and 15 more (19 total)
- **Hooks** — auto-protection against dangerous operations
- **Rules** — language-specific coding standards
- **Sync** — configs for Claude Code, Cursor, Codex, Gemini, Aider

## What You Get at Each Tier

### L1: Quick Start (8 files)
For when you just want Claude to understand your project.
```bash
harness install --tier L1 .
```
- CLAUDE.md with your stack info
- Constitution with Iron Laws
- Sync to all 5 AI tools

### L2: Developer (default, ~50 files)
For daily development work.
```bash
harness install .    # L2 is default
```
- Everything in L1
- Full settings.json with permissions
- 39 language-specific rules (TypeScript, Python, Go, Kotlin, Swift, PHP + common)
- 24 skills (`/commit`, `/test`, `/plan`, etc.)
- Safety hooks (block dangerous ops, config protection)
- .mcp.json for web fetching

### L3: Orchestration (~80 files)
For complex multi-step tasks with multiple AI models.
```bash
harness install --tier L3 .
```
- Everything in L2
- Bash orchestrator (Opus plans → Sonnet codes → Haiku checks)
- Instincts system (auto-learning from sessions)
- Cross-model consultation

### L4: Full Harness (~160 files)
For teams and large projects.
```bash
harness install --tier L4 .
```
- Everything in L3
- 12 specialized agents (code-reviewer, security-reviewer, tdd-guide, etc.)
- CI/CD workflows
- Linters, design docs, runbooks

### L5: Swarm (~200+ files)
Experimental. For massive parallel agent orchestration.
```bash
harness install --tier L5 .
```
- Everything in L4
- Ruflo swarm agents and MCP tools

---

## Daily Workflow

### Before coding: Plan
```
/plan implement user authentication
```
Claude enters plan mode — explores codebase, designs approach, gets your approval before writing code. Use this for any task that touches more than 2-3 files.

### Writing code: Use skills
```
/test                    — Write tests first (Iron Law!)
/debug                   — Investigate bugs systematically
/spec new-feature        — Create detailed spec for features >1hr
/component UserCard      — Generate component with types and tests
```

### Before committing: Quality check
```
/commit                  — Runs quality gates, formats message, stages files
/review                  — Review code for security, quality, performance
/audit                   — Verify code matches spec
```

### Complex tasks: Orchestrate (L3+)
```bash
# Multi-model orchestration
./scripts/orchestrate.sh --preset balanced "Refactor auth module"

# Cross-model review
./scripts/consult-models.sh "Review this API design"
```

### All available skills
```
/commit      — Commit with quality gates
/test        — Write and run tests
/plan        — Plan before implementing
/spec        — Create feature specification
/review      — Code review (security, quality)
/debug       — Systematic debugging
/deploy      — Deploy with pre-flight checks
/docs        — Update documentation
/refactor    — Behavior-preserving cleanup
/audit       — Verify code matches spec
/consult     — Multi-model consultation
/orchestrate — Multi-step task with brain+hands
/component   — Generate UI component
/pr          — Create pull request
/gardener    — Background quality scan
/autoresearch — Measure and optimize
/chub        — Fetch API docs before coding
/learn       — Record a pattern/gotcha
```

---

## Iron Laws (from Superpowers)

These are enforced via constitution.md in every project:

### Law 1: Test First
> NO PRODUCTION CODE WITHOUT A FAILING TEST FIRST

If you wrote code before the test, **delete it**. Not "adapt," not "reference." Delete.
- Red → Green → Refactor. No exceptions.
- Use `/test` skill to write tests first.

### Law 2: Fresh Verification
> NO COMPLETION CLAIMS WITHOUT FRESH VERIFICATION EVIDENCE

You cannot say "tests pass" without running them **in the current message**.
- Gate: identify → run → read output → verify → claim.

---

## What Each Generated File Does

| File | Purpose |
|------|---------|
| `CLAUDE.md` | Entry point for Claude — stack, commands, skills, rules |
| `.ai/constitution.md` | Non-negotiable principles that gate all work |
| `.ai/config.yaml` | Universal config (source of truth) |
| `.ai/identity.json` | Detected project metadata |
| `.claude/settings.json` | Permissions, hooks, model config |
| `.mcp.json` | MCP server configuration |
| `hooks/` | Runtime safety hooks |
| `.ai/rules/` | Quality gates, security rules |
| `.ai/skills/` | Skill definitions (YAML source) |
| `.claude/skills/` | Skills in Claude format (generated) |
| `.claude/rules/` | Language-specific rules |

---

## Profile-Based Skill Filtering

Install only the skills relevant to your project type:

```bash
harness install --profile api .          # Backend: commit, test, api-design, backend, deep-research
harness install --profile web .          # Frontend: commit, test, frontend, e2e-testing, component
harness install --profile data .         # Data science: commit, test, backend, deep-research
harness install --profile fullstack .    # Everything (default)
```

Core workflow skills (commit, test, plan, review, debug, etc.) are **always installed**. Profile filtering only affects knowledge skills (api-design, backend, frontend, e2e-testing, deep-research).

---

## Custom Overrides

Add your own skills, hooks, or rules without forking:

```
~/Downloads/ai-harness/overrides/
├── skills/my-skill/SKILL.md    # Your custom skill
├── hooks/pre-tool-use/my.sh    # Your custom hook
└── rules/my-rules.md           # Your custom rules
```

Overrides are applied **on top** of tier files during install. See `overrides/README.md`.

---

## For Existing Projects

```bash
harness onboard ~/existing-project
```

This will:
1. **Scan** — detect language, framework, tests, CI, database
2. **Show results** — what it found and what it recommends
3. **Ask** — confirm tier and proceed
4. **Install** — without overwriting your existing files (no-clobber)

---

## Updating

```bash
# Pull latest from all upstream repos
harness update

# Re-apply updates to your project
harness update --apply ~/my-project
```

---

## Parallel Work (Agent Teams)

For L4+ projects, you can run multiple Claude sessions in parallel:

```bash
# Enable experimental agent teams
export CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1

# Each team member gets their own context window
# Coordination via shared task list in .ai/tasks/
```

For isolated parallel work, use git worktrees:
```bash
git worktree add ../feature-auth -b feature/auth
git worktree add ../feature-api -b feature/api
# Run separate Claude sessions in each worktree
```

---

## Scale-Adaptive Planning

Not every task needs a full spec→plan→implement cycle:

| Task Size | What To Do |
|-----------|-----------|
| Bug fix (<30 min) | `/debug` → fix → `/test` → `/commit` |
| Small feature (30min-2hr) | `/plan` → implement → `/test` → `/commit` |
| Medium feature (2-8hr) | `/spec` → `/plan` → implement → `/review` → `/commit` |
| Large feature (>8hr) | Review constitution → `/spec` → `/plan` → parallel impl → `/review` → merge |

---

## How It All Fits Together

```
┌─────────────────────────────────────────────────┐
│  YOUR PROJECT                                    │
│                                                  │
│  CLAUDE.md ──→ AI reads this first              │
│       ↓                                          │
│  .ai/constitution.md ──→ Gates all operations   │
│       ↓                                          │
│  .claude/settings.json ──→ Permissions + hooks  │
│       ↓                                          │
│  .claude/skills/ ──→ /commit, /test, /plan...   │
│       ↓                                          │
│  .claude/rules/ ──→ Language-specific standards  │
│       ↓                                          │
│  hooks/ ──→ Auto-protection on every operation  │
│       ↓                                          │
│  .mcp.json ──→ External tool access             │
│                                                  │
│  scripts/orchestrate.sh ──→ Multi-model (L3+)   │
│  scripts/sync-ai-configs.sh ──→ Sync all tools  │
└─────────────────────────────────────────────────┘
```

---

## Sources

This harness combines the best from:
- **ai-first-template** — orchestrator, .ai/ sync, quality gates
- **everything-claude-code** (116K stars) — 39 language rules, 3 commands, guardrails
- **superpowers** (127K stars) — Iron Laws, TDD, writing-plans
- **shanraisshan/best-practice** — settings, hooks, MCP, tips
- Ideas from: Spec Kit, gstack, Get Shit Done, BMAD, OpenSpec

---

## Troubleshooting

**"Stop hook error: Failed with non-blocking status code"**
→ Non-critical. Hooks fail open by design. The operation continues normally.

**"ECC installer failed, copying rules manually"**
→ Node.js not installed or ECC has issues. Rules are copied directly as fallback.

**Placeholders like {{TEST_CMD}} still showing**
→ Run `harness install .` again — it generates fresh files from templates.

**Want to change settings after install?**
→ Edit `.claude/settings.json` directly. It won't be overwritten on re-install (no-clobber).
