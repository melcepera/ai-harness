# ai-harness — Repository Map

> What each upstream repo provides, how they work together, and what to use when.

## The 3 Active Sources (files copied into your project)

These repos are the **engine** — harness.sh copies files from them into your project:

### 1. ai-first-template (OURS)
**Role:** Foundation — structure, orchestrator, hooks, sync engine
**What it provides:**
- `.ai/` directory structure (source of truth)
- `hooks/` — 25 safety hooks (block dangerous ops, secret protection, etc.)
- `scripts/orchestrate.sh` — multi-model orchestrator (Opus→Sonnet→Haiku)
- `scripts/sync-ai-configs.sh` — sync to Claude/Cursor/Codex/Gemini/Aider
- `.claude/skills/` — 19 core skills (/commit, /test, /plan, /review, etc.)
- `.claude/rules/` — quality gates, security, commit rules
- Quality gates G0-G10

### 2. everything-claude-code (ECC, 116K stars)
**Role:** Content library — language-specific rules, agents, commands
**What it provides:**
- `rules/` — coding standards for 14 languages (TS, Python, Go, Java, Rust, etc.)
- `agents/` — 32 specialized agents (code-reviewer, security-reviewer, etc.)
- `commands/` — 60+ slash commands
- `skills/` — 135 domain skills (framework-specific, etc.)
- `hooks/hooks.json` — additional hook definitions
**Install:** ECC has its own Node.js installer that harness.sh calls

### 3. ruflo (L5 only, experimental)
**Role:** Swarm orchestration — multi-agent coordination
**What it provides:**
- `.claude/agents/` — 36 specialized swarm agents
- `.claude/skills/` — 40+ swarm skills
- `.claude/commands/` — swarm commands
- `.claude/helpers/` — routing, memory, hooks
**Warning:** Ruflo source code doesn't compile. We only use its .claude/ config files.

---

## The 3 Practice Sources (skills, agents, commands copied)

These repos have **real usable files** (skills, agents, commands) that should be copied:

### 4. superpowers (127K stars)
**Role:** Methodology — TDD enforcement, plan writing, code review
**Usable files:**
- `skills/` — 14 skills (test-driven-development, writing-plans, brainstorming, etc.)
- `agents/code-reviewer.md` — two-stage review agent
- `commands/` — brainstorm.md, execute-plan.md, write-plan.md
**Key value:** Iron Laws (TDD-first, verification-before-completion), writing-plans format

### 5. get-shit-done (44K stars)
**Role:** Wave execution, context-fresh agents, workflow guards
**Usable files:**
- `agents/` — 18 agents (gsd-planner, gsd-executor, gsd-debugger, etc.)
- `hooks/` — 5 JS hooks (statusline, context-monitor, workflow-guard, etc.)
- `commands/gsd/` — 60+ commands (do, plan, debug, cleanup, etc.)
**Key value:** Wave execution pattern, fresh 200K contexts, dependency-aware parallelism

### 6. gstack (55K stars)
**Role:** Specialist skills — review, QA, ship, browser testing
**Usable files:**
- 23+ skill directories (review, ship, qa, codex, browse, benchmark, etc.)
- `bin/` — 26 CLI tools
**Key value:** Cross-model review (/codex), browser QA, release engineering

---

## The 3 Reference Sources (read, don't copy)

These repos are **documentation/templates** — we read them, adapted ideas into our templates:

### 7. claude-code-best-practice (shanraisshan)
**Role:** Reference guide — how to configure Claude Code
**What we took:** Full settings.json spec (60+ settings), hooks guide (22 events),
MCP configuration, Boris tips, agent frontmatter (16 fields)
**Adapted into:** templates/settings.json.tmpl, templates/constitution.md.tmpl, docs/USER-GUIDE.md

### 8. spec-kit (83K stars)
**Role:** Spec-driven development templates
**What we took:** Constitution pattern, spec traceability
**Adapted into:** templates/constitution.md.tmpl

### 9. bmad-method (43K stars)
**Role:** Scale-adaptive planning, SDLC agent personas
**What we took:** Task-size → process table
**Adapted into:** templates/constitution.md.tmpl (scale-adaptive planning section)

---

## How They Don't Conflict

```
Layer 1: STRUCTURE (ai-first-template)
  .ai/ source of truth, hooks, sync engine, orchestrator
  
Layer 2: LANGUAGE CONTENT (ECC)
  Rules, agents, commands for your specific language/framework
  
Layer 3: METHODOLOGY (superpowers, get-shit-done, gstack)
  HOW to work: TDD, wave execution, cross-model review
  
Layer 4: REFERENCE (best-practice, spec-kit, bmad-method)
  Knowledge that shaped our templates (not copied directly)
  
Layer 5: EXPERIMENTAL (ruflo)
  Swarm orchestration (L5 tier only)
```

Each layer provides something different. No two repos write to the same file.

---

## When To Use What

| I want to... | Use this |
|-------------|----------|
| Set up a new project | `harness install .` (uses layers 1-3 automatically) |
| Write code with TDD | `/test` skill + Iron Laws (from superpowers) |
| Plan a complex task | `/plan` skill + writing-plans format (from superpowers) |
| Review code | `/review` skill + cross-model (from gstack idea) |
| Multi-model orchestration | `./scripts/orchestrate.sh` (L3+, from ai-first-template) |
| Debug a bug | `/debug` skill (from ai-first-template) |
| Ship a release | `/pr` skill (from ai-first-template) |
| Learn Claude Code features | Read upstream/claude-code-best-practice/ |
| Understand wave execution | Read upstream/get-shit-done/ README |

---

## Updating Upstream Repos

```bash
# Pull latest from ALL upstreams
harness update

# See what changed
cd ~/Downloads/ai-harness
git diff upstream/

# Apply updates to your project
harness update --apply ~/my-project
```
