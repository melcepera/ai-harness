# ai-harness — Daily Workflow Guide

> Stop reading docs. Here's what you actually do every day.

## Setup (once)

```bash
alias harness=~/Downloads/ai-harness/harness.sh
cd ~/my-project
harness install .
```

Done. Everything is configured.

## Your 5 daily commands

| When | Command | What happens |
|------|---------|-------------|
| Before any complex task | `/plan` | Claude researches codebase, proposes approach, you approve |
| Writing code | `/test` | Write tests FIRST (Iron Law), then implement |
| Ready to save | `/commit` | Quality gates run, message formatted, staged |
| Want a second opinion | `/review` | Security + quality + performance check |
| Big decision | `/consult` | Multi-model or multi-perspective analysis |

That's it. Everything else is optional.

## Full workflow (for features > 1 hour)

```
Step 1: DECIDE (do we need this?)
  ./scripts/consult-models.sh "Should we add real-time notifications?" --panel
  → Product, Builder, Analyst, Growth, Critic give perspectives
  → You decide: yes/no/modified

Step 2: SPECIFY (what exactly?)
  /spec real-time-notifications
  → Creates docs/features/real-time-notifications.md
  → Acceptance criteria, requirements, non-goals

Step 3: PLAN (how to build it?)
  /plan implement real-time notifications per spec
  → Claude explores codebase, proposes architecture
  → You approve or adjust

Step 4: BUILD (orchestrator does the work) [L3+]
  ./scripts/orchestrate.sh --preset balanced "Implement real-time notifications"
  → Brain (Opus) decomposes into tasks
  → Hands (Sonnet) execute — architect, coder, tester, reviewer roles auto-assigned
  → Verifier checks each task
  → You review results

Step 5: SHIP
  /review → /commit → /pr
```

## Orchestrator roles (automatic)

When the orchestrator breaks your task into subtasks, each gets a specialized prompt:

| Subtask contains | Role assigned | What it does |
|-----------------|---------------|-------------|
| "design", "architecture", "schema" | **Architect** | Proposes structure, interfaces, dependencies |
| "test", "tdd", "coverage" | **Tester** | Writes tests first, runs them, reports results |
| "review", "audit", "security" | **Reviewer** | Checks quality, security, spec compliance |
| Everything else | **Coder** | Implements the actual code |

You don't choose roles — the orchestrator routes automatically by keywords in the task.

## Consult panel roles

```bash
./scripts/consult-models.sh "Your question" --panel
```

| Role | Asks | Output |
|------|------|--------|
| **Product** | Is this worth building? | Priority + what to cut |
| **Builder** | Can we build this? | Feasibility + effort estimate |
| **Analyst** | How do we measure? | KPIs + success criteria |
| **Growth** | How does this scale? | Channels + unit economics |
| **Critic** | What could go wrong? | Top 3 risks + blind spots |

## What's protecting you (hooks)

These run automatically on every operation — you don't need to think about them:

| Hook | What it prevents |
|------|-----------------|
| block-dangerous-ops | `rm -rf`, `git push --force`, etc. |
| secret-protection | Secrets in code or commits |
| config-protection | Linter/formatter config weakening |
| test-tamper-detect | `it.skip`, `.only` in test files |
| test-reminder | Reminds to test after code changes |
| suggest-compact | Suggests `/compact` at 50% context |
| tdd-guard | Warns if source file has no corresponding test (strict profile) |

## Scale-adaptive planning

Not every task needs the full workflow:

| Task size | Just do this |
|-----------|-------------|
| Bug fix (<30 min) | `/debug` → fix → `/test` → `/commit` |
| Small change (30min-2hr) | `/plan` → code → `/test` → `/commit` |
| Feature (2-8hr) | `/spec` → `/plan` → code → `/review` → `/commit` |
| Large feature (>8hr) | consult `--panel` → `/spec` → orchestrate → `/review` → `/pr` |

## Testing your prompts (promptfoo)

```bash
# Evaluate all role prompts against test cases
npx promptfoo eval

# View results in browser
npx promptfoo view

# Red-team prompts for security
npx promptfoo redteam generate
```

Config: `promptfooconfig.yaml` at project root.

## What NOT to worry about

- **Quality gates** — enforced automatically by hooks + /commit skill
- **Iron Laws** — in constitution.md, Claude reads them automatically
- **Language rules** — ECC rules loaded for your detected language
- **Sync** — all 5 tools (Claude, Cursor, Codex, Gemini, Aider) auto-synced at install
- **Reference methodology** — superpowers/gstack/GSD in .ai/reference/, Claude reads when relevant
