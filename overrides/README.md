# Overrides

Drop your custom skills, hooks, or rules here. They get applied on top of tier files during `harness install`.

## Structure

```
overrides/
├── skills/           # Custom skills (copied to .claude/skills/)
│   └── my-skill/
│       └── SKILL.md
├── hooks/            # Custom hooks (copied to hooks/)
│   └── post-tool-use/
│       └── my-hook.sh
└── rules/            # Custom rules (copied to .claude/rules/)
    └── my-rules.md
```

## How it works

1. Harness installs tier files (no-clobber — won't overwrite existing)
2. Overrides are applied **on top** (will overwrite matching files)
3. Placeholders are filled after overrides

## Examples

### Add a Django skill

```
overrides/skills/django/SKILL.md
```

### Add a custom pre-commit hook

```
overrides/hooks/pre-tool-use/my-check.sh
```

### Override a language rule

```
overrides/rules/python-custom.md
```
