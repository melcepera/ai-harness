# ai-harness — How It All Works

> One document that explains everything. Read top to bottom.

---

## What is this

ai-harness is a CLI tool that makes any project AI-ready in 30 seconds. One command — and you have Claude Code (+ Cursor, Codex, Gemini, Aider) configured with rules, safety hooks, skills, and orchestration.

```bash
harness install .
```

---

## System Architecture (3 Layers)

```
┌─────────────────────────────────────────────────────────────┐
│  LAYER 1: PROTECTION (automatic, you don't think about it)  │
│                                                              │
│  24 hooks: block dangerous ops, remind about tests,          │
│  suggest workflow, scan for secrets                          │
│  → you just work, the system has your back                   │
├─────────────────────────────────────────────────────────────┤
│  LAYER 2: SKILLS (you invoke when needed)                    │
│                                                              │
│  24 skills: /plan, /test, /commit, /review, /spec,           │
│  /api-design, /backend, /frontend, /e2e-testing, etc.        │
│  → Claude knows when to suggest each one                     │
├─────────────────────────────────────────────────────────────┤
│  LAYER 3: ORCHESTRATION (for complex tasks)                  │
│                                                              │
│  orchestrate.sh: breaks task into parts, assigns to          │
│  models, verifies results, merges                            │
│  → use for tasks >2 hours                                    │
└─────────────────────────────────────────────────────────────┘
```

---

## Daily Workflow (5 Commands)

You use **only these 5 commands** for 95% of work:

| Command | When | What it does |
|---------|------|-------------|
| `/plan` | Before any task >30 min | Claude studies codebase, proposes approach, you approve |
| `/test` | Before writing code | Writes tests FIRST (Iron Law), then you implement |
| `/commit` | Ready to save | Runs quality gates, formats commit message |
| `/review` | Want a second opinion | Checks security, quality, performance |
| `/consult` | Big decision | Multi-perspective analysis |

---

## Which Workflow by Task Size

```
Bug fix (< 30 min):
  /debug → fix → /test → /commit

Small task (30 min — 2 hours):
  /plan → write code → /test → /commit

Feature (2 — 8 hours):
  /spec → /plan → write code → /review → /commit → /pr

Large feature (> 8 hours):
  /consult → /spec → orchestrate.sh → /review → /pr
```

**The `scale-adaptive` hook will remind you** — if you're editing 5+ files without a plan, it suggests /plan. At 8+ files, it recommends /spec.

---

## What Each Skill Does

### Workflow Skills (19 — development process)

| Skill | Purpose | Example |
|-------|---------|---------|
| `/plan` | Plan before coding | `/plan add authentication` |
| `/spec` | Write spec for features >1hr | `/spec real-time-notifications` |
| `/test` | Write tests (TDD) | `/test src/auth/service.ts` |
| `/commit` | Commit with quality checks | `/commit` |
| `/review` | Code review | `/review` |
| `/audit` | Verify code matches spec | `/audit docs/features/auth.md` |
| `/debug` | Systematic debugging | `/debug TypeError in login` |
| `/refactor` | Restructure without behavior change | `/refactor extract useAuth hook` |
| `/deploy` | Deploy (staging/prod) | `/deploy staging` |
| `/pr` | Create Pull Request | `/pr` |
| `/docs` | Update documentation | `/docs` |
| `/component` | Create UI component | `/component UserCard` |
| `/orchestrate` | Multi-model orchestration | `/orchestrate "big task"` |
| `/consult` | Multi-model perspectives | `/consult "do we need Redis?"` |
| `/autoresearch` | Measure and optimize | `/autoresearch bundle size` |
| `/gardener` | Background quality scan | `/gardener` |
| `/learn` | Record lesson/pattern | `/learn "Zod schemas shared"` |
| `/chub` | Fetch API docs before coding | `/chub stripe` |
| `/codemap-updater` | Update codebase map | `/codemap-updater` |

### Knowledge Skills (5 — coding patterns)

These are about **how to write code correctly**, not process:

| Skill | Purpose | When to use |
|-------|---------|-------------|
| `/api-design` | REST API patterns | Designing endpoints, pagination, error codes |
| `/backend` | Backend architecture | Repository/Service/Controller, caching, N+1 |
| `/frontend` | React/Next.js patterns | State management, data fetching, forms, perf |
| `/e2e-testing` | Playwright E2E tests | Page Object Model, flaky tests, CI integration |
| `/deep-research` | Deep web research | Need a report with citations and sources |

---

## What Hooks Do (Automatic Protection)

You **don't invoke** these — they run on every operation:

### Block (you cannot do this)
- `rm -rf`, `git push --force`, `git reset --hard`
- Secrets in code (API keys, passwords, tokens)
- `--no-verify` on git commands
- Weakening linter/formatter configs

### Warn (you can continue, but think)
- Editing code without tests → "TDD Guard: no test file for this file"
- 5+ files without a plan → "Consider /plan"
- 8+ files → "Feature-size task, consider /spec"
- Context 50%+ → "Consider /compact"
- `it.skip`, `.only` in tests → "Test tampering detected"

### Monitor (record for analytics)
- Log tool usage to .ai/observations.jsonl
- Track session cost
- Save session state for next session
- Governance audit trail for security events

---

## Orchestrator (For Large Tasks)

When a task is too big for a single session. The orchestrator has **5 phases**:

```
Phase 0: PREFLIGHT    Check config, models available, budget
Phase 1: PLANNING     Brain decomposes task → YAML task list
Phase 2: EXECUTION    Hands execute tasks (parallel if independent)
Phase 3: VERIFICATION Verifier checks each task (PASS/FAIL/NEEDS_FIXES)
Phase 4: INTEGRATION  Quality gates, report, commit readiness
```

### How roles work

The orchestrator has **6 roles**, each with its own prompt in `.ai/prompts/`:

```
BRAIN (brain.txt)              — plans and decomposes (never writes code)
  │
  ├→ ARCHITECT (hand-architect.txt) — designs interfaces, file structure
  ├→ CODER (hand-claude.txt)        — implements code
  ├→ TESTER (hand-tester.txt)       — writes tests (TDD)
  └→ REVIEWER (hand-reviewer.txt)   — reviews for security, quality
         │
         └→ VERIFIER (verifier.txt) — final verdict: PASS / FAIL / NEEDS_FIXES
```

**Roles are assigned automatically** by keywords in the task name:

| Keywords in task | Role assigned | What it does |
|-----------------|---------------|-------------|
| "design", "architecture", "schema" | Architect | Interfaces, dependencies, risks — no code |
| "test", "testing", "coverage", "tdd" | Tester | Writes tests first, runs them |
| "review", "audit", "security" | Reviewer | Quality, security, spec compliance |
| Everything else | Coder | Implements the actual code |

You don't choose roles — Brain creates tasks with descriptive names, orchestrator routes automatically.

### Consult panel (separate from orchestrator)

`/consult` or `./scripts/consult-models.sh --panel` runs **5 perspectives in parallel**:

| Role | Prompt | Question it answers |
|------|--------|-------------------|
| Product | consult-product.txt | Worth building? Priority? What to cut? |
| Builder | consult-builder.txt | Can we build this? Effort estimate? |
| Analyst | consult-analyst.txt | How to measure? KPIs? |
| Growth | consult-growth.txt | How does this scale? |
| Critic | consult-critic.txt | What could go wrong? Blind spots? |

### Commands

```bash
# Basic run
./scripts/orchestrate.sh --preset balanced "Refactor auth module"

# Plan only, no execution
./scripts/orchestrate.sh --dry-run "task"

# Competing solutions (3 approaches, pick best)
./scripts/orchestrate.sh --race 3 "task"

# Force single agent (for sequential tasks)
./scripts/orchestrate.sh --single-agent "task"

# Isolated execution (no network, for untrusted code)
./scripts/orchestrate.sh --isolated "Review PR #123"
```

### Presets

| Preset | Brain | Hands | When |
|--------|-------|-------|------|
| `economy` | Haiku | Ollama, Haiku | Save tokens, simple tasks |
| `balanced` | Sonnet | Sonnet, Haiku | Default |
| `quality` | Opus | Sonnet, Haiku | Maximum quality |
| `inverted` | Sonnet | Opus | Complex implementation (+31% per research) |
| `speed` | Sonnet | Sonnet, Haiku, Gemini | Maximum speed |
| `critical` | Opus | Sonnet | Security, manual review required |

### Auto-Routing (decides approach automatically)

The orchestrator **automatically** selects the best approach:
- **Sequential task** → single-agent (multi-agent degrades by -70%)
- **Parallelizable** → decomposes into subtasks (+80% improvement)
- **Unclear approach** → race mode (3 approaches, best wins)

---

## Agents (Specialized AI Workers)

12 agents in `.claude/agents/` — Claude Code picks the right one automatically when you delegate work via the Agent tool:

| Agent | Specialization |
|-------|---------------|
| code-reviewer | Code quality, patterns, security, performance |
| security-reviewer | OWASP top 10, auth, secrets, injection |
| typescript-reviewer | Types, generics, strict mode, no-any |
| python-reviewer | Typing, mypy, imports, virtual env |
| tdd-guide | Write tests BEFORE implementation, red-green-refactor |
| architect | System design, trade-offs, architecture decisions |
| planner | Decompose features into tasks with acceptance criteria |
| refactor-cleaner | Dead code, DRY violations, behavior-preserving cleanup |
| doc-updater | Sync documentation when code changes |
| build-error-resolver | Fix build, compile, type errors — minimal targeted fixes |
| loop-operator | Autonomous recurring tasks, monitoring, failure handling |
| harness-optimizer | Tune harness config — hooks, instincts, coverage |

**Agents vs Roles:** Roles are orchestrator-internal (brain, architect, coder, tester, reviewer, verifier). Agents are Claude Code-level — they work in your main session when Claude decides to delegate.

---

## Tiers (How Much Tooling to Install)

```bash
harness install --tier L1 .    # Minimal: CLAUDE.md + config
harness install .              # L2 default: + skills, hooks, rules
harness install --tier L3 .    # + orchestrator
harness install --tier L4 .    # + all agents, CI, linters
harness install --tier L5 .    # + Ruflo swarm (experimental)
```

**Start with L2** (default). Move to L3 when you need orchestration.

---

## Profiles (Which Skills to Install)

```bash
harness install --profile api .        # Backend: + api-design, backend
harness install --profile web .        # Frontend: + frontend, e2e-testing
harness install --profile fullstack .  # Everything (default)
harness install --profile data .       # Data science: + backend, deep-research
```

Core skills (commit, test, plan, review, debug...) are **always installed**. Profiles only filter knowledge skills.

---

## Promptfoo (Prompt Testing)

**What:** promptfoo tests that our prompts (brain.txt, hand-*.txt) work correctly. It's like unit tests, but for AI prompts.

**When to use:**
- Changed an orchestrator prompt → run eval to make sure it still works
- Want to compare quality across models → promptfoo shows a comparison table
- Red-team: check prompts don't lead to unsafe behavior

```bash
# Run all prompt tests (20 test cases across 7 prompts)
npx promptfoo eval

# Open results dashboard in browser
npx promptfoo view

# Config: promptfooconfig.yaml in project root
```

**What it tests:**
- Brain (orchestrator) → produces valid YAML task list, assigns correct models
- Coder → follows patterns, no `any` types, handles errors
- Architect → provides interfaces and file structure, no implementation code
- Tester → covers happy path + error paths + boundary values
- Reviewer → catches SQL injection, hardcoded secrets, PII logging
- Verifier → passes good code, fails incomplete implementations
- Consult (Product/Critic) → identifies priorities, risks, YAGNI

**You don't need** to run this daily. It's for when you modify orchestrator prompts.

---

## What's In Your Project After Install

```
YOUR PROJECT/
├── CLAUDE.md                    ← Claude reads this first (your stack, commands)
├── .mcp.json                    ← MCP servers (web fetch + Context7 API docs)
├── .ai/
│   ├── config.yaml              ← Source of truth for all AI config
│   ├── constitution.md          ← Iron Laws + quality gates (non-negotiable)
│   ├── prompts/                 ← 12 role prompts (brain, hands, verifier, consult)
│   ├── skills/                  ← Skill definitions (YAML, source of truth)
│   ├── orchestration/           ← Orchestrator config, presets, routing rules
│   ├── instincts/               ← Pattern triggers (spec-first, test-before-commit)
│   ├── reference/               ← Methodology from top repos (superpowers, gstack, GSD)
│   └── session/                 ← Session state, events, last-session.md
├── .claude/
│   ├── settings.json            ← Permissions + 24 hooks + model config
│   ├── skills/                  ← 24 skills (SKILL.md format, Claude reads)
│   ├── agents/                  ← 12 specialized agents
│   └── rules/                   ← 39 language rules (TypeScript, Python, Go...)
├── hooks/                       ← 27 bash scripts (safety, pipeline, audit)
│   ├── pre-tool-use/            ← Block dangerous ops, scan secrets
│   ├── post-tool-use/           ← Test reminders, TDD guard, pipeline check
│   ├── stop/                    ← Session persist, cost tracker, governance
│   └── run-with-flags.sh        ← Central dispatcher with profile gating
└── scripts/
    ├── orchestrate.sh           ← Multi-model orchestrator (L3+)
    ├── consult-models.sh        ← Multi-perspective consultation
    ├── sync-ai-configs.sh       ← Sync .ai/ → Claude, Cursor, Codex, Gemini, Aider
    └── lib/                     ← Orchestrator modules (config, state, routing, race...)
```

---

## Overrides (Your Extensions)

Add your own skills, hooks, or rules without forking:

```
~/Downloads/ai-harness/overrides/
├── skills/django/SKILL.md       # Your custom skill → /django
├── hooks/pre-tool-use/my.sh     # Your custom hook
└── rules/my-team-rules.md       # Your custom rules
```

Overrides are applied **on top** of tier files during `harness install`.

---

## Isolation (Sandboxed Execution)

For untrusted code or race mode:

```bash
# Force isolation
./scripts/orchestrate.sh --isolated "Review PR from fork"

# Auto-activates when:
# - Race mode (each racer gets a sandbox)
# - HOOK_PROFILE=strict
# - Security-type tasks
# - Description contains: "untrusted", "PR review", "external code"
```

**What's isolated:** network denied (except localhost), filesystem restricted to project dir + /tmp.

**Methods:** sandbox-exec (macOS, no deps) → Docker (any OS) → warn and continue.

---

## Quality Gates (G0-G10)

Every `/commit` runs these checks. All must pass — no exceptions.

| Gate | Name | What it checks | When |
|------|------|---------------|------|
| **G0** | Triage | No file >500 lines, string inputs have max length, no N+1 | Before any work |
| **G1** | Spec | Feature spec exists at `docs/features/{name}.md` | New features |
| **G2** | Plan | Plan exists with task breakdown | Tasks >1hr |
| **G3** | Design | Responsive, accessible, loading/error states | UI changes |
| **G4** | Code | Follows patterns, no `any` types, errors handled | Always |
| **G5** | Types | `tsc --noEmit` passes (or equivalent) | Always |
| **G6** | Tests | All tests pass, new code has tests | Always |
| **G7** | Docs | README updated, inline comments for complex logic | When relevant |
| **G8** | Security | No secrets, dependencies audited | Pre-merge |
| **G9** | Performance | No N+1, bundle size within budget | Performance-critical |
| **G10** | Agent Quality | CLAUDE.md ≤100 lines, skills valid, docs fresh | AI-first projects |

**How they're enforced:**
- `/commit` skill runs G5+G6 automatically (build + test commands)
- Hooks enforce G0 (file sizes), G4 (TDD guard), G8 (secret scan) on every operation
- Orchestrator runs G5+G6 after each task execution (test→fix loop, max 3 attempts)
- G1-G3 enforced by `pipeline-check` hook (warns if missing spec/plan)

---

## What You DON'T Need to Do

- **Don't** read all 5 docs — this document covers everything
- **Don't** memorize all 24 skills — hooks will suggest the right one
- **Don't** configure hooks — they work out of the box
- **Don't** run promptfoo — unless you're modifying orchestrator prompts
- **Don't** use L3+ — unless tasks don't fit in a single Claude session

---

## Quick Start (30 Seconds)

```bash
# 1. Install
alias harness=~/Downloads/ai-harness/harness.sh
cd ~/my-project
harness install .

# 2. Work
# Claude will suggest which skills to use.
# Hooks automatically protect you from mistakes.
# When the task is large — use the orchestrator.
```
