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
  → Brain assesses complexity (decomposability, tool count)
  → Auto-routes: single-agent for sequential tasks, multi-agent for parallel
  → Hands execute — architect, coder, tester, reviewer roles auto-assigned
  → Verifier checks each task
  → You review results

Step 5: SHIP
  /review → /commit → /pr
```

## Architecture routing (automatic, based on Google/MIT research)

The orchestrator auto-selects the best approach based on task properties:

| Task property | Architecture chosen | Why |
|--------------|-------------------|-----|
| Sequential (each step depends on previous) | **Single-agent** | Multi-agent degrades up to -70% |
| Parallel-decomposable (independent domains) | **Centralized MAS** | Up to +80.8% improvement |
| >12 files + low decomposability | **Single-agent** | Overhead 6x worse |
| Complex implementation tasks | **Inverted** (Sonnet plans, Opus codes) | +31% per research |

Override with flags:
```bash
./scripts/orchestrate.sh --single-agent "task"         # Force single-agent
./scripts/orchestrate.sh --preset inverted "task"       # Weak brain + strong hands
./scripts/orchestrate.sh --race 3 "task"               # 3 competing solutions, pick best
```

## Race mode (isolated competing solutions)

When you're unsure which approach is best, `--race N` runs N competing solutions in **isolated git worktrees**:

```bash
./scripts/orchestrate.sh --race 3 "Refactor auth module"
```

What happens:
1. Creates 3 git worktrees (separate copies of your repo)
2. Runs the task in each, with different models for diversity
3. Compares all diffs, picks the best implementation
4. Merges winner's changes, cleans up worktrees

**When to use race mode:**
- Complex refactors where multiple approaches are viable
- You want to compare model outputs (Opus vs Sonnet vs Haiku)
- Baseline is low — you're not sure the first try will work

**When NOT to use (auto-declined):**
- Sequential tasks (decomposability ≤ 2) — errors amplify 17.2x
- Too many files (>15 tools) — overhead per racer too high
- Budget exceeded — each racer costs extra tokens

## Isolation (network & filesystem sandboxing)

The orchestrator can run tasks in an isolated sandbox — no network access, restricted filesystem:

```bash
./scripts/orchestrate.sh --isolated "Review this PR code"
./scripts/orchestrate.sh --race 3 "task"    # Race mode auto-activates isolation
```

**Auto-activates when:**
- Race mode (`--race`) — each racer gets its own sandbox
- Strict profile (`HOOK_PROFILE=strict`)
- Security-type tasks
- Task mentions: "untrusted", "PR review", "external code", "third-party"

**Methods (auto-detected):**

| Method | Platform | What it does |
|--------|----------|-------------|
| sandbox-exec | macOS | Deny network, restrict fs to project + /tmp. No deps needed |
| Docker | Any | `--network none`, 2GB memory, 2 CPUs. Needs Docker |
| none | Fallback | Warns and continues without isolation |

Localhost always allowed (needed for test runners and dev servers).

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

**Safety (block dangerous actions):**

| Hook | What it prevents |
|------|-----------------|
| block-dangerous-ops | `rm -rf`, `git push --force`, etc. |
| secret-protection | Secrets in code or commits |
| security-scan | eval(), innerHTML, SQL injection patterns |
| config-protection | Linter/formatter config weakening |
| block-no-verify | `--no-verify` on git commands |
| unicode-detect | Invisible unicode characters in code |

**Pipeline enforcement (keep you on track):**

| Hook | What it does |
|------|-------------|
| pipeline-check | Warns if >5 files changed without /plan, or >4 new files without /spec |
| scale-adaptive | Suggests right workflow by task size (bug fix vs feature vs large) |
| tdd-guard | Warns if source file has no corresponding test |
| test-tamper-detect | `it.skip`, `.only` in test files |
| test-reminder | Reminds to run tests after code changes |
| suggest-compact | Suggests `/compact` at 50% context |

**Audit (track what happened):**

| Hook | What it does |
|------|-------------|
| observe | Logs tool usage to .ai/observations.jsonl |
| governance-capture | Audit trail for security events |
| session-persist | Saves session summary for next session |
| cost-tracker | Tracks token usage and costs |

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
