# ai-harness — Quick Start

## Step 1: Install (30 seconds)

```bash
# One-time alias setup
echo 'alias harness=~/Downloads/ai-harness/harness.sh' >> ~/.zshrc && source ~/.zshrc

# Install into your project
cd ~/your-project
harness install .
```

Done. Open the project in Claude Code (or Cursor, Codex, Gemini, Aider).

## Step 2: What you now have

```
YOUR PROJECT/
├── CLAUDE.md              ← Claude reads this first (your stack, commands, rules)
├── .mcp.json              ← MCP servers (web fetch + API docs)
├── .ai/
│   ├── constitution.md    ← Iron Laws + quality gates (non-negotiable)
│   └── reference/         ← Best practices from top repos (Claude reads for context)
├── .claude/
│   ├── settings.json      ← 24 hooks auto-protecting you
│   ├── skills/            ← 24 slash commands (/commit, /test, /plan, etc.)
│   └── agents/            ← 12 specialized agents with persistent memory
└── hooks/                 ← Safety automation (runs on every operation)
```

## Step 3: Your daily commands

**You only need 5 commands:**

| Command | When to use | What happens |
|---------|------------|-------------|
| `/plan` | Before any task > 30 min | Claude researches, plans, you approve |
| `/test` | Before writing code | Writes tests FIRST (Iron Law) |
| `/commit` | When ready to save | Quality gates + formatted message |
| `/review` | Want a second opinion | Security + quality + performance check |
| `/consult` | Big decision | Multi-perspective analysis |

## Step 4: Pick the right approach by task size

| Task | Do this |
|------|---------|
| **Fix a bug** | `/debug` → fix → `/test` → `/commit` |
| **Small change** | `/plan` → code → `/test` → `/commit` |
| **New feature** | `/spec` → `/plan` → code → `/review` → `/commit` |
| **Big decision** | `./scripts/consult-models.sh "question" --panel` |
| **Complex multi-file task** | `./scripts/orchestrate.sh --preset balanced "task"` (L3+) |

## What's protecting you automatically

These hooks run on EVERY operation — you do nothing:

- **Blocks** dangerous commands (rm -rf, git push --force)
- **Blocks** committing secrets and API keys
- **Blocks** weakening linter/formatter configs
- **Warns** if you edit code without tests (TDD Guard)
- **Warns** about test.skip, .only in test files
- **Suggests** /compact when context gets heavy
- **Saves** session state for next time

## Tiers (you chose at install)

| Tier | For | Command |
|------|-----|---------|
| **L1** | Just make Claude understand my project | `harness install --tier L1 .` |
| **L2** | Daily development (DEFAULT) | `harness install .` |
| **L3** | Multi-model orchestration (Opus→Sonnet→Haiku) | `harness install --tier L3 .` |
| **L4** | Full agent fleet + CI | `harness install --tier L4 .` |
| **L5** | Experimental swarm (Ruflo) | `harness install --tier L5 .` |

Tiers are cumulative: L3 = L1 + L2 + L3.

## Updating

```bash
harness update              # Pull latest from all upstream repos
harness update --apply .    # Re-apply to your project
```

## Testing prompts (optional)

```bash
npx promptfoo eval    # Test all AI prompts against assertions
npx promptfoo view    # Open results dashboard in browser
```

## Security scan (optional)

```bash
./scripts/agent-shield.sh --quick    # 44 security checks
```

## That's it

Everything else is automatic. Read `docs/HOW-IT-WORKS.md` for the full picture — one document that explains everything.
