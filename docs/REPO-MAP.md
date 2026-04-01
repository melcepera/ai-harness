# ai-harness — Repository Map

> What each upstream repo does and how they work together.

## How the layers work

```
YOUR PROJECT after "harness install ."
│
├── .claude/skills/        ← 19 CORE SKILLS (only source: ai-first-template)
│                            These are what you invoke: /commit, /test, /plan, etc.
│
├── .claude/rules/         ← LANGUAGE RULES (source: ECC, 39 rules, 8 languages)
│                            TypeScript, Python, Go, Kotlin, Swift, PHP + common
│
├── .claude/agents/        ← AGENTS (source: ai-first-template, 12 agents)
│                            code-reviewer, security-reviewer, tdd-guide, etc.
│
├── .claude/settings.json  ← SETTINGS (source: our template)
│                            19 hooks, permissions, deny rules
│
├── .ai/reference/         ← METHODOLOGY REFERENCE (read-only, not invocable)
│   ├── superpowers/       ← TDD Iron Laws, writing-plans format, two-stage review
│   ├── get-shit-done/     ← Wave execution agents, GSD planning methodology
│   └── gstack/            ← Cross-model review, QA, ship, browser testing
│
├── .ai/constitution.md   ← PROJECT CONSTITUTION (ideas from Spec Kit + BMAD + Superpowers)
│
├── hooks/                 ← SAFETY HOOKS (source: ai-first-template)
│                            25 bash hooks, all wired in settings.json
│
└── scripts/orchestrate.sh ← ORCHESTRATOR (source: ai-first-template, L3+)
                             Brain (Opus) → Hands (Sonnet) → Verify (Haiku)
```

## The 7 upstream repos

### Active sources (files copied into your project)

| Repo | What it provides | Where files go |
|------|-----------------|---------------|
| **ai-first-template** | Structure, 24 hooks, 24 skills, 12 agents, orchestrator, sync | `.ai/`, `.claude/skills/`, `.claude/agents/`, `hooks/`, `scripts/` |
| **everything-claude-code** (116K stars) | 39 language rules (8 langs), 3 commands, guardrails | `.claude/rules/`, `.claude/commands/` |
| **ruflo** (L5 only) | Swarm agents/commands (experimental) | `.claude/agents/`, `.claude/commands/` |

### Reference sources (methodology docs, Claude reads them for context)

| Repo | What it provides | Where files go |
|------|-----------------|---------------|
| **superpowers** (127K stars) | TDD Iron Laws, writing-plans, two-stage review | `.ai/reference/superpowers/` |
| **get-shit-done** (44K stars) | Wave execution, dependency-aware planning | `.ai/reference/get-shit-done/` |
| **gstack** (55K stars) | Cross-model review, QA, ship, browser testing | `.ai/reference/gstack/` |
| **claude-code-best-practice** | Settings guide, hooks docs, Boris tips | Shaped our templates (not copied) |
| **awesome-claude-code** | Catalog of all Claude Code tools | Identifies gaps (agnix, parry, Dippy) |

### Evaluated and skipped (no value for our system)

| Repo | Why skipped |
|------|------------|
| **OpenViking** (ByteDance) | Context DB — different problem, no Claude integration |
| **LightRAG** | RAG framework — not relevant to agent orchestration |
| **ui-ux-pro-max-skill** | UI design only — not our domain |

### Available for prompt testing

| Tool | What it does |
|------|-------------|
| **promptfoo** (~/Downloads/promptfoo/) | LLM eval + red-team CLI. Run `npx promptfoo eval` to test our prompts |

### Why reference, not skills?

These repos each define their OWN /review, /test, /plan skills. If we installed them as skills, you'd have 3 competing /review commands and no way to know which runs.

Instead, they live in `.ai/reference/`. Claude reads them for methodology (how to write plans, how to do TDD) but you invoke our 24 core skills. No conflicts.

## No conflicts guaranteed

- **Skills:** Only 19 core skills in `.claude/skills/`. No duplicates.
- **Hooks:** 27 bash scripts, 24 wired in settings.json across 6 event types. No dead code.
- **Settings:** Protected from ECC installer and sync overwrite.
- **Reference:** In `.ai/reference/`, never touched by sync.
- **Agents:** All have `memory: project` for persistent knowledge across sessions.
- **Prompts:** Testable via promptfoo (`npx promptfoo eval`).

## Known gaps (next improvements)

| Gap | Tool to fill it | Status |
|-----|----------------|--------|
| Lint our own configs | agnix | Not yet integrated |
| Prompt injection scanning | parry | Not yet integrated |
| Smart auto-approve | Dippy | Not yet integrated |
| Cost visualization | ccusage/ccflare | Not yet integrated |

## Updating

```bash
harness update              # Pull latest from all 7 upstreams
harness update --apply .    # Re-apply to project
```
