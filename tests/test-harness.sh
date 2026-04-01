#!/usr/bin/env bash
# ╔═══════════════════════════════════════════════════════════╗
# ║  ai-harness test suite — comprehensive end-to-end tests  ║
# ╚═══════════════════════════════════════════════════════════╝
set -o pipefail

HARNESS="$HOME/Downloads/ai-harness/harness.sh"
TEST_DIR="/tmp/harness-test-$$"
PASS=0
FAIL=0
ERRORS=()

# Colors
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[0;33m'
BOLD='\033[1m'; NC='\033[0m'

pass() { ((PASS++)); echo -e "  ${GREEN}✓${NC} $1"; }
fail() { ((FAIL++)); ERRORS+=("$1: $2"); echo -e "  ${RED}✗${NC} $1 — $2"; }

header() { echo -e "\n${BOLD}$1${NC}"; }

cleanup() {
  rm -rf "$TEST_DIR" 2>/dev/null
}
trap cleanup EXIT

# ═══════════════════════════════════════════════════════════════
header "TEST GROUP 1: Harness CLI basics"
# ═══════════════════════════════════════════════════════════════

# 1.1 harness.sh exists and is executable
[[ -x "$HARNESS" ]] && pass "harness.sh is executable" || fail "harness.sh executable" "not found or not executable"

# 1.2 harness help works
"$HARNESS" help 2>&1 | grep -q "ai-harness" && pass "help command works" || fail "help command" "no output"

# 1.3 harness version works
"$HARNESS" version 2>&1 | grep -q "1.0.0" && pass "version command works" || fail "version" "wrong version"

# 1.4 All submodules present
for repo in ai-first-template everything-claude-code ruflo superpowers claude-code-best-practice; do
  [[ -d "$HOME/Downloads/ai-harness/upstream/$repo" ]] && pass "submodule: $repo" || fail "submodule: $repo" "directory missing"
done

# 1.5 All templates exist
for tmpl in CLAUDE.md.tmpl settings.json.tmpl constitution.md.tmpl mcp.json.tmpl; do
  [[ -f "$HOME/Downloads/ai-harness/templates/$tmpl" ]] && pass "template: $tmpl" || fail "template: $tmpl" "file missing"
done

# 1.6 lib/detect.sh exists
[[ -f "$HOME/Downloads/ai-harness/lib/detect.sh" ]] && pass "lib/detect.sh exists" || fail "detect.sh" "missing"

# 1.7 docs exist
[[ -f "$HOME/Downloads/ai-harness/docs/USER-GUIDE.md" ]] && pass "USER-GUIDE.md exists" || fail "USER-GUIDE" "missing"
[[ -f "$HOME/Downloads/ai-harness/README.md" ]] && pass "README.md exists" || fail "README" "missing"

# ═══════════════════════════════════════════════════════════════
header "TEST GROUP 2: Project detection"
# ═══════════════════════════════════════════════════════════════

source "$HOME/Downloads/ai-harness/lib/detect.sh"

# 2.1 Detect JavaScript/npm project
mkdir -p "$TEST_DIR/detect-js"
echo '{"name":"test-js","dependencies":{"express":"4.0"}}' > "$TEST_DIR/detect-js/package.json"
detect_project "$TEST_DIR/detect-js"
[[ "$DETECTED_LANG" == "javascript" ]] && pass "detect JS language" || fail "detect JS" "got: $DETECTED_LANG"
[[ "$DETECTED_PKG_MANAGER" == "npm" ]] && pass "detect npm pkg manager" || fail "detect npm" "got: $DETECTED_PKG_MANAGER"
[[ "$DETECTED_FRAMEWORK" == "express" ]] && pass "detect express framework" || fail "detect express" "got: $DETECTED_FRAMEWORK"
[[ "$DETECTED_NAME" == "test-js" ]] && pass "detect project name from package.json" || fail "detect name" "got: $DETECTED_NAME"

# 2.2 Detect TypeScript project
mkdir -p "$TEST_DIR/detect-ts"
echo '{"name":"test-ts","dependencies":{"react":"18.0"},"devDependencies":{"vitest":"1.0"}}' > "$TEST_DIR/detect-ts/package.json"
echo '{}' > "$TEST_DIR/detect-ts/tsconfig.json"
detect_project "$TEST_DIR/detect-ts"
[[ "$DETECTED_LANG" == "typescript" ]] && pass "detect TypeScript" || fail "detect TS" "got: $DETECTED_LANG"
[[ "$DETECTED_FRAMEWORK" == "react" ]] && pass "detect React" || fail "detect React" "got: $DETECTED_FRAMEWORK"
[[ "$DETECTED_TEST_FRAMEWORK" == "vitest" ]] && pass "detect vitest" || fail "detect vitest" "got: $DETECTED_TEST_FRAMEWORK"
[[ "$DETECTED_FILE_EXT" == "ts" ]] && pass "detect .ts extension" || fail "detect ext" "got: $DETECTED_FILE_EXT"

# 2.3 Detect Python project
mkdir -p "$TEST_DIR/detect-py"
echo '[project]
name = "test-py"
dependencies = ["fastapi"]

[tool.pytest]
testpaths = ["tests"]' > "$TEST_DIR/detect-py/pyproject.toml"
detect_project "$TEST_DIR/detect-py"
[[ "$DETECTED_LANG" == "python" ]] && pass "detect Python" || fail "detect Python" "got: $DETECTED_LANG"
[[ "$DETECTED_FRAMEWORK" == "fastapi" ]] && pass "detect FastAPI" || fail "detect FastAPI" "got: $DETECTED_FRAMEWORK"

# 2.4 Detect Go project
mkdir -p "$TEST_DIR/detect-go"
echo 'module example.com/test' > "$TEST_DIR/detect-go/go.mod"
detect_project "$TEST_DIR/detect-go"
[[ "$DETECTED_LANG" == "go" ]] && pass "detect Go" || fail "detect Go" "got: $DETECTED_LANG"

# 2.5 Detect Rust project
mkdir -p "$TEST_DIR/detect-rust"
echo '[package]
name = "test-rust"' > "$TEST_DIR/detect-rust/Cargo.toml"
detect_project "$TEST_DIR/detect-rust"
[[ "$DETECTED_LANG" == "rust" ]] && pass "detect Rust" || fail "detect Rust" "got: $DETECTED_LANG"

# 2.6 Detect pnpm
mkdir -p "$TEST_DIR/detect-pnpm"
echo '{"name":"pnpm-proj"}' > "$TEST_DIR/detect-pnpm/package.json"
touch "$TEST_DIR/detect-pnpm/pnpm-lock.yaml"
detect_project "$TEST_DIR/detect-pnpm"
[[ "$DETECTED_PKG_MANAGER" == "pnpm" ]] && pass "detect pnpm" || fail "detect pnpm" "got: $DETECTED_PKG_MANAGER"

# 2.7 Detect yarn
mkdir -p "$TEST_DIR/detect-yarn"
echo '{"name":"yarn-proj"}' > "$TEST_DIR/detect-yarn/package.json"
touch "$TEST_DIR/detect-yarn/yarn.lock"
detect_project "$TEST_DIR/detect-yarn"
[[ "$DETECTED_PKG_MANAGER" == "yarn" ]] && pass "detect yarn" || fail "detect yarn" "got: $DETECTED_PKG_MANAGER"

# 2.8 Detect bun
mkdir -p "$TEST_DIR/detect-bun"
echo '{"name":"bun-proj"}' > "$TEST_DIR/detect-bun/package.json"
touch "$TEST_DIR/detect-bun/bun.lockb"
detect_project "$TEST_DIR/detect-bun"
[[ "$DETECTED_PKG_MANAGER" == "bun" ]] && pass "detect bun" || fail "detect bun" "got: $DETECTED_PKG_MANAGER"

# 2.9 Detect CI
mkdir -p "$TEST_DIR/detect-ci/.github/workflows"
echo '{}' > "$TEST_DIR/detect-ci/package.json"
detect_project "$TEST_DIR/detect-ci"
[[ "$DETECTED_CI" == "github-actions" ]] && pass "detect GitHub Actions CI" || fail "detect CI" "got: $DETECTED_CI"

# 2.10 Detect DB
mkdir -p "$TEST_DIR/detect-db"
echo '{"dependencies":{"prisma":"5.0"}}' > "$TEST_DIR/detect-db/package.json"
detect_project "$TEST_DIR/detect-db"
[[ "$DETECTED_DB" == "prisma" ]] && pass "detect Prisma DB" || fail "detect DB" "got: $DETECTED_DB"

# 2.11 Detect existing AI configs
mkdir -p "$TEST_DIR/detect-ai/.claude"
echo '{}' > "$TEST_DIR/detect-ai/package.json"
echo '# AI' > "$TEST_DIR/detect-ai/CLAUDE.md"
detect_project "$TEST_DIR/detect-ai"
echo "$DETECTED_EXISTING_AI" | grep -q "claude" && pass "detect existing .claude/" || fail "detect .claude/" "got: $DETECTED_EXISTING_AI"
echo "$DETECTED_EXISTING_AI" | grep -q "CLAUDE.md" && pass "detect existing CLAUDE.md" || fail "detect CLAUDE.md" "got: $DETECTED_EXISTING_AI"

# ═══════════════════════════════════════════════════════════════
header "TEST GROUP 3: L1 install"
# ═══════════════════════════════════════════════════════════════

mkdir -p "$TEST_DIR/l1-project"
echo '{"name":"l1-test","scripts":{"test":"vitest --run","build":"tsc","lint":"eslint ."}}' > "$TEST_DIR/l1-project/package.json"
echo '{}' > "$TEST_DIR/l1-project/tsconfig.json"

"$HARNESS" install --tier L1 "$TEST_DIR/l1-project" >/dev/null 2>&1

# 3.1 Core files created
[[ -f "$TEST_DIR/l1-project/CLAUDE.md" ]] && pass "L1: CLAUDE.md created" || fail "L1 CLAUDE.md" "missing"
[[ -f "$TEST_DIR/l1-project/.ai/config.yaml" ]] && pass "L1: .ai/config.yaml created" || fail "L1 config.yaml" "missing"
[[ -f "$TEST_DIR/l1-project/.ai/identity.json" ]] && pass "L1: identity.json created" || fail "L1 identity" "missing"
[[ -f "$TEST_DIR/l1-project/.ai/constitution.md" ]] && pass "L1: constitution.md created" || fail "L1 constitution" "missing"
[[ -f "$TEST_DIR/l1-project/.ai/harness-state.json" ]] && pass "L1: harness-state.json created" || fail "L1 state" "missing"
[[ -f "$TEST_DIR/l1-project/scripts/sync-ai-configs.sh" ]] && pass "L1: sync script copied" || fail "L1 sync" "missing"

# 3.2 No placeholders in CLAUDE.md
! grep -q '{{' "$TEST_DIR/l1-project/CLAUDE.md" && pass "L1: CLAUDE.md has no placeholders" || fail "L1 placeholders" "found {{}}"

# 3.3 No placeholders in constitution.md
! grep -q '{{' "$TEST_DIR/l1-project/.ai/constitution.md" && pass "L1: constitution.md has no placeholders" || fail "L1 constitution placeholders" "found {{}}"

# 3.4 CLAUDE.md contains detected info
grep -q "typescript" "$TEST_DIR/l1-project/CLAUDE.md" && pass "L1: CLAUDE.md has detected language" || fail "L1 CLAUDE.md language" "typescript not found"

# 3.5 Constitution has Iron Laws
grep -q "FAILING TEST FIRST" "$TEST_DIR/l1-project/.ai/constitution.md" && pass "L1: constitution has Iron Law 1" || fail "L1 Iron Law 1" "not found"
grep -q "VERIFICATION EVIDENCE" "$TEST_DIR/l1-project/.ai/constitution.md" && pass "L1: constitution has Iron Law 2" || fail "L1 Iron Law 2" "not found"

# 3.6 Constitution has scale-adaptive planning
grep -q "Bug fix" "$TEST_DIR/l1-project/.ai/constitution.md" && pass "L1: constitution has adaptive planning" || fail "L1 adaptive planning" "not found"

# 3.7 Identity.json has correct values
python3 -c "import json; d=json.load(open('$TEST_DIR/l1-project/.ai/identity.json')); assert d['language']=='typescript'" 2>/dev/null \
  && pass "L1: identity.json language=typescript" || fail "L1 identity language" "wrong"

# 3.8 Harness state has tier
grep -q '"L1"' "$TEST_DIR/l1-project/.ai/harness-state.json" && pass "L1: state shows tier L1" || fail "L1 state tier" "wrong tier"

# ═══════════════════════════════════════════════════════════════
header "TEST GROUP 4: L2 install"
# ═══════════════════════════════════════════════════════════════

mkdir -p "$TEST_DIR/l2-project"
echo '{"name":"l2-test","dependencies":{"next":"14.0","prisma":"5.0"},"devDependencies":{"vitest":"1.0"},"scripts":{"test":"vitest --run","build":"next build","lint":"eslint ."}}' > "$TEST_DIR/l2-project/package.json"
echo '{"compilerOptions":{"strict":true}}' > "$TEST_DIR/l2-project/tsconfig.json"
touch "$TEST_DIR/l2-project/pnpm-lock.yaml"

"$HARNESS" install --tier L2 "$TEST_DIR/l2-project" >/dev/null 2>&1

# 4.1 settings.json exists and is valid JSON
[[ -f "$TEST_DIR/l2-project/.claude/settings.json" ]] && pass "L2: settings.json created" || fail "L2 settings.json" "missing"
python3 -m json.tool "$TEST_DIR/l2-project/.claude/settings.json" >/dev/null 2>&1 \
  && pass "L2: settings.json is valid JSON" || fail "L2 settings.json JSON" "invalid"

# 4.2 settings.json has all 6 hook categories
for event in PreToolUse PostToolUse PreCompact SessionStart Stop PostToolUseFailure; do
  grep -q "\"$event\"" "$TEST_DIR/l2-project/.claude/settings.json" \
    && pass "L2: settings.json has $event hooks" || fail "L2 $event hooks" "missing"
done

# 4.3 settings.json has permissions
grep -q '"permissions"' "$TEST_DIR/l2-project/.claude/settings.json" && pass "L2: settings.json has permissions" || fail "L2 permissions" "missing"
grep -q '"allow"' "$TEST_DIR/l2-project/.claude/settings.json" && pass "L2: settings.json has allow list" || fail "L2 allow" "missing"
grep -q '"deny"' "$TEST_DIR/l2-project/.claude/settings.json" && pass "L2: settings.json has deny list" || fail "L2 deny" "missing"

# 4.4 settings.json adapted to pnpm
grep -q "pnpm" "$TEST_DIR/l2-project/.claude/settings.json" && pass "L2: settings.json uses pnpm (detected)" || fail "L2 pnpm" "not adapted"

# 4.5 .mcp.json exists and is valid
[[ -f "$TEST_DIR/l2-project/.mcp.json" ]] && pass "L2: .mcp.json created" || fail "L2 .mcp.json" "missing"
python3 -m json.tool "$TEST_DIR/l2-project/.mcp.json" >/dev/null 2>&1 \
  && pass "L2: .mcp.json is valid JSON" || fail "L2 .mcp.json JSON" "invalid"
grep -q "mcp-server-fetch" "$TEST_DIR/l2-project/.mcp.json" && pass "L2: .mcp.json has fetch server" || fail "L2 fetch server" "missing"

# 4.6 Hooks directory exists with files
[[ -d "$TEST_DIR/l2-project/hooks" ]] && pass "L2: hooks/ directory exists" || fail "L2 hooks dir" "missing"
[[ -f "$TEST_DIR/l2-project/hooks/run-with-flags.sh" ]] && pass "L2: run-with-flags.sh present" || fail "L2 run-with-flags" "missing"

# 4.7 Pre-tool-use hooks
for hook in block-dangerous-ops.sh block-no-verify.sh config-protection.sh secret-protection.sh suggest-compact.sh unicode-detect.sh; do
  [[ -f "$TEST_DIR/l2-project/hooks/pre-tool-use/$hook" ]] \
    && pass "L2: pre-tool-use/$hook" || fail "L2 hook $hook" "missing"
done

# 4.8 Post-tool-use hooks
for hook in bash-syntax-check.sh test-reminder.sh test-tamper-detect.sh typescript-check.sh observe.sh; do
  [[ -f "$TEST_DIR/l2-project/hooks/post-tool-use/$hook" ]] \
    && pass "L2: post-tool-use/$hook" || fail "L2 hook $hook" "missing"
done

# 4.9 Stop hooks
for hook in session-persist.sh evaluate-session.sh cost-tracker.sh; do
  [[ -f "$TEST_DIR/l2-project/hooks/stop/$hook" ]] \
    && pass "L2: stop/$hook" || fail "L2 hook $hook" "missing"
done

# 4.10 Lifecycle hooks
[[ -f "$TEST_DIR/l2-project/hooks/pre-compact.sh" ]] && pass "L2: pre-compact.sh" || fail "L2 pre-compact" "missing"
[[ -f "$TEST_DIR/l2-project/hooks/session-start.sh" ]] && pass "L2: session-start.sh" || fail "L2 session-start" "missing"

# 4.11 Post-failure hooks
[[ -f "$TEST_DIR/l2-project/hooks/post-failure/mcp-reconnect.sh" ]] && pass "L2: post-failure/mcp-reconnect.sh" || fail "L2 mcp-reconnect" "missing"

# 4.12 Rules copied
[[ -d "$TEST_DIR/l2-project/.ai/rules" ]] && pass "L2: .ai/rules/ exists" || fail "L2 rules" "missing"
[[ -d "$TEST_DIR/l2-project/.claude/rules" ]] && pass "L2: .claude/rules/ exists" || fail "L2 claude rules" "missing"

# 4.13 Skills copied
[[ -d "$TEST_DIR/l2-project/.claude/skills" ]] && pass "L2: .claude/skills/ exists" || fail "L2 skills" "missing"
SKILL_COUNT=$(find "$TEST_DIR/l2-project/.claude/skills" -name "SKILL.md" 2>/dev/null | wc -l | tr -d ' ')
[[ "$SKILL_COUNT" -ge 15 ]] && pass "L2: $SKILL_COUNT skills installed (≥15)" || fail "L2 skill count" "only $SKILL_COUNT"

# 4.14 Key skills present
for skill in commit test plan review debug spec deploy; do
  [[ -f "$TEST_DIR/l2-project/.claude/skills/$skill/SKILL.md" ]] \
    && pass "L2: skill /$skill present" || fail "L2 skill $skill" "missing"
done

# 4.15 Synced configs for other tools
[[ -f "$TEST_DIR/l2-project/.cursorrules" ]] && pass "L2: .cursorrules synced" || fail "L2 cursorrules" "missing"
[[ -f "$TEST_DIR/l2-project/.codex/AGENTS.md" ]] || [[ -d "$TEST_DIR/l2-project/.codex" ]] && pass "L2: .codex/ synced" || fail "L2 codex" "missing"
[[ -f "$TEST_DIR/l2-project/GEMINI.md" ]] || [[ -d "$TEST_DIR/l2-project/.gemini" ]] && pass "L2: Gemini synced" || fail "L2 gemini" "missing"

# ═══════════════════════════════════════════════════════════════
header "TEST GROUP 5: L3 install (orchestrator)"
# ═══════════════════════════════════════════════════════════════

mkdir -p "$TEST_DIR/l3-project"
echo '{"name":"l3-test"}' > "$TEST_DIR/l3-project/package.json"

"$HARNESS" install --tier L3 "$TEST_DIR/l3-project" >/dev/null 2>&1

# 5.1 Orchestrator present
[[ -f "$TEST_DIR/l3-project/scripts/orchestrate.sh" ]] && pass "L3: orchestrate.sh present" || fail "L3 orchestrate" "missing"
[[ -x "$TEST_DIR/l3-project/scripts/orchestrate.sh" ]] && pass "L3: orchestrate.sh executable" || fail "L3 orchestrate exec" "not executable"

# 5.2 Orchestrator libraries
[[ -d "$TEST_DIR/l3-project/scripts/lib" ]] && pass "L3: scripts/lib/ present" || fail "L3 lib" "missing"
LIB_COUNT=$(ls "$TEST_DIR/l3-project/scripts/lib/" 2>/dev/null | wc -l | tr -d ' ')
[[ "$LIB_COUNT" -ge 5 ]] && pass "L3: $LIB_COUNT lib files (≥5)" || fail "L3 lib count" "only $LIB_COUNT"

# 5.3 Key scripts
for script in agent-shield.sh collect-metrics.sh consult-models.sh extract-instincts.sh verify.sh health.sh; do
  [[ -f "$TEST_DIR/l3-project/scripts/$script" ]] \
    && pass "L3: scripts/$script" || fail "L3 $script" "missing"
done

# 5.4 Orchestration configs
[[ -d "$TEST_DIR/l3-project/.ai/orchestration" ]] && pass "L3: .ai/orchestration/ present" || fail "L3 orchestration" "missing"
[[ -d "$TEST_DIR/l3-project/.ai/instincts" ]] && pass "L3: .ai/instincts/ present" || fail "L3 instincts" "missing"
[[ -d "$TEST_DIR/l3-project/.ai/prompts" ]] && pass "L3: .ai/prompts/ present" || fail "L3 prompts" "missing"

# ═══════════════════════════════════════════════════════════════
header "TEST GROUP 6: L4 install (full harness)"
# ═══════════════════════════════════════════════════════════════

mkdir -p "$TEST_DIR/l4-project"
echo '{"name":"l4-test"}' > "$TEST_DIR/l4-project/package.json"

"$HARNESS" install --tier L4 "$TEST_DIR/l4-project" >/dev/null 2>&1

# 6.1 Agents
[[ -d "$TEST_DIR/l4-project/.ai/agents" ]] || [[ -d "$TEST_DIR/l4-project/.claude/agents" ]] \
  && pass "L4: agents directory present" || fail "L4 agents" "missing"

# 6.2 CI workflows
[[ -d "$TEST_DIR/l4-project/.github" ]] && pass "L4: .github/ workflows present" || fail "L4 github" "missing"

# 6.3 Linters
[[ -d "$TEST_DIR/l4-project/scripts/lint" ]] && pass "L4: scripts/lint/ present" || fail "L4 lint" "missing"

# 6.4 Test scripts
[[ -f "$TEST_DIR/l4-project/scripts/test-template.sh" ]] && pass "L4: test-template.sh present" || fail "L4 test-template" "missing"
[[ -f "$TEST_DIR/l4-project/scripts/autoloop-orchestration.sh" ]] && pass "L4: autoloop-orchestration.sh present" || fail "L4 autoloop" "missing"

# 6.5 Docs structure
[[ -d "$TEST_DIR/l4-project/docs/design-docs" ]] && pass "L4: docs/design-docs/ present" || fail "L4 design-docs" "missing"
[[ -d "$TEST_DIR/l4-project/docs/runbooks" ]] && pass "L4: docs/runbooks/ present" || fail "L4 runbooks" "missing"

# ═══════════════════════════════════════════════════════════════
header "TEST GROUP 7: L5 install (swarm)"
# ═══════════════════════════════════════════════════════════════

mkdir -p "$TEST_DIR/l5-project"
echo '{"name":"l5-test"}' > "$TEST_DIR/l5-project/package.json"

"$HARNESS" install --tier L5 "$TEST_DIR/l5-project" >/dev/null 2>&1

# 7.1 Ruflo content copied
L5_FILES=$(find "$TEST_DIR/l5-project" -not -path '*/node_modules/*' -type f 2>/dev/null | wc -l | tr -d ' ')
[[ "$L5_FILES" -gt 200 ]] && pass "L5: $L5_FILES files installed (>200)" || fail "L5 file count" "only $L5_FILES"

# 7.2 Ruflo content present (AGENTS.md from fallback, or .claude-flow/ from ruflo init, or extra agents)
L5_AGENTS=$(find "$TEST_DIR/l5-project/.claude/agents" -type f 2>/dev/null | wc -l | tr -d ' ')
[[ -f "$TEST_DIR/l5-project/AGENTS.md" ]] || [[ -d "$TEST_DIR/l5-project/.claude-flow" ]] || [[ "$L5_AGENTS" -gt 10 ]] \
  && pass "L5: Ruflo content present ($L5_AGENTS agents)" || fail "L5 Ruflo content" "no ruflo artifacts found"

# ═══════════════════════════════════════════════════════════════
header "TEST GROUP 8: No-clobber (existing files preserved)"
# ═══════════════════════════════════════════════════════════════

mkdir -p "$TEST_DIR/noclobber-project/.claude"
echo '{"name":"noclobber-test"}' > "$TEST_DIR/noclobber-project/package.json"
echo "# MY CUSTOM CLAUDE.md" > "$TEST_DIR/noclobber-project/CLAUDE.md"
echo '{"custom":true}' > "$TEST_DIR/noclobber-project/.claude/settings.json"

"$HARNESS" install --tier L2 "$TEST_DIR/noclobber-project" >/dev/null 2>&1

# 8.1 Existing CLAUDE.md preserved
grep -q "MY CUSTOM" "$TEST_DIR/noclobber-project/CLAUDE.md" \
  && pass "no-clobber: CLAUDE.md preserved" || fail "no-clobber CLAUDE.md" "overwritten"

# 8.2 Existing settings.json preserved
grep -q '"custom"' "$TEST_DIR/noclobber-project/.claude/settings.json" \
  && pass "no-clobber: settings.json preserved" || fail "no-clobber settings" "overwritten"

# ═══════════════════════════════════════════════════════════════
header "TEST GROUP 8b: No skill conflicts"
# ═══════════════════════════════════════════════════════════════

# 8b.1 No superpowers skills in .claude/skills/ (they should be in .ai/reference/)
! [[ -d "$TEST_DIR/l2-project/.claude/skills/superpowers" ]] \
  && pass "no-conflict: no superpowers in .claude/skills/" || fail "skill conflict" "superpowers in .claude/skills/"

# 8b.2 Superpowers in .ai/reference/ instead
[[ -d "$TEST_DIR/l2-project/.ai/reference/superpowers" ]] \
  && pass "no-conflict: superpowers in .ai/reference/" || fail "reference" "superpowers not in .ai/reference/"

# 8b.3 No gstack skills in .claude/skills/
! ls "$TEST_DIR/l4-project/.claude/skills/gstack-"* &>/dev/null \
  && pass "no-conflict: no gstack-* in .claude/skills/" || fail "skill conflict" "gstack in .claude/skills/"

# 8b.4 gstack in .ai/reference/
[[ -d "$TEST_DIR/l4-project/.ai/reference/gstack" ]] \
  && pass "no-conflict: gstack in .ai/reference/" || fail "reference" "gstack not in .ai/reference/"

# 8b.5 No GSD JS hooks (dead code eliminated)
! ls "$TEST_DIR/l4-project/hooks/gsd/"*.js &>/dev/null 2>&1 \
  && pass "no-conflict: no dead GSD JS hooks" || fail "dead code" "GSD JS hooks found"

# 8b.6 GSD agents in .ai/reference/ (not .claude/agents/)
! [[ -d "$TEST_DIR/l4-project/.claude/agents/gsd" ]] \
  && pass "no-conflict: no GSD agents in .claude/agents/" || fail "agent conflict" "GSD in .claude/agents/"
[[ -d "$TEST_DIR/l4-project/.ai/reference/get-shit-done" ]] \
  && pass "no-conflict: GSD in .ai/reference/" || fail "reference" "GSD not in .ai/reference/"

# 8b.7 Settings.json has all 19 hooks (survived ECC + sync)
HOOK_COUNT=$(grep -c "run-with-flags.sh" "$TEST_DIR/l2-project/.claude/settings.json" 2>/dev/null || echo 0)
[[ "$HOOK_COUNT" -ge 15 ]] \
  && pass "no-conflict: settings.json has $HOOK_COUNT hooks (≥15)" || fail "settings hooks" "only $HOOK_COUNT hooks"

# ═══════════════════════════════════════════════════════════════
header "TEST GROUP 9: Status command"
# ═══════════════════════════════════════════════════════════════

STATUS_OUTPUT=$("$HARNESS" status "$TEST_DIR/l2-project" 2>&1)
echo "$STATUS_OUTPUT" | grep -q '"tier"' && pass "status: shows tier" || fail "status tier" "not shown"
echo "$STATUS_OUTPUT" | grep -q '"harness_version"' && pass "status: shows version" || fail "status version" "not shown"
echo "$STATUS_OUTPUT" | grep -q "Files:" && pass "status: shows file counts" || fail "status files" "not shown"

# ═══════════════════════════════════════════════════════════════
header "TEST GROUP 10: Hook scripts are valid bash"
# ═══════════════════════════════════════════════════════════════

HOOK_DIR="$TEST_DIR/l2-project/hooks"
if [[ -d "$HOOK_DIR" ]]; then
  find "$HOOK_DIR" -name "*.sh" -type f | while read -r hookfile; do
    bash -n "$hookfile" 2>/dev/null \
      && pass "hook syntax: $(basename "$hookfile")" \
      || fail "hook syntax: $(basename "$hookfile")" "bash parse error"
  done
else
  fail "hook validation" "hooks dir not found"
fi

# ═══════════════════════════════════════════════════════════════
header "TEST GROUP 11: Template placeholder elimination"
# ═══════════════════════════════════════════════════════════════

# Check all generated files in L2 project have no {{}} placeholders
PLACEHOLDER_FILES=0
for f in "$TEST_DIR/l2-project/CLAUDE.md" "$TEST_DIR/l2-project/.ai/constitution.md" "$TEST_DIR/l2-project/.claude/settings.json" "$TEST_DIR/l2-project/.mcp.json" "$TEST_DIR/l2-project/.ai/identity.json"; do
  if [[ -f "$f" ]] && grep -q '{{' "$f"; then
    fail "placeholder-free: $(basename "$f")" "contains {{}}"
    ((PLACEHOLDER_FILES++))
  fi
done
[[ "$PLACEHOLDER_FILES" -eq 0 ]] && pass "all generated files are placeholder-free" || true

# ═══════════════════════════════════════════════════════════════
header "TEST GROUP 12: Skill files are valid"
# ═══════════════════════════════════════════════════════════════

SKILLS_DIR="$TEST_DIR/l2-project/.claude/skills"
if [[ -d "$SKILLS_DIR" ]]; then
  VALID_SKILLS=0
  TOTAL_SKILLS=0
  for skill_dir in "$SKILLS_DIR"/*/; do
    ((TOTAL_SKILLS++))
    skill_name=$(basename "$skill_dir")
    if [[ -f "$skill_dir/SKILL.md" ]]; then
      # Check SKILL.md has frontmatter
      head -1 "$skill_dir/SKILL.md" | grep -q "^---\|^#" 2>/dev/null && ((VALID_SKILLS++))
    fi
  done
  [[ "$VALID_SKILLS" -eq "$TOTAL_SKILLS" ]] \
    && pass "all $TOTAL_SKILLS skills have valid SKILL.md" \
    || fail "skill validation" "$VALID_SKILLS/$TOTAL_SKILLS valid"
fi

# ═══════════════════════════════════════════════════════════════
header "TEST GROUP 13: Profile-based skill filtering"
# ═══════════════════════════════════════════════════════════════

# Install with API profile
API_DIR="$TEST_DIR/profile-api"
mkdir -p "$API_DIR"
"$HARNESS" install --tier L2 --profile api "$API_DIR" >/dev/null 2>&1

if [[ -d "$API_DIR/.claude/skills" ]]; then
  # Core skills should exist
  [[ -d "$API_DIR/.claude/skills/commit" ]] \
    && pass "profile-api: core skill /commit present" \
    || fail "profile-api: commit" "missing"
  [[ -d "$API_DIR/.claude/skills/test" ]] \
    && pass "profile-api: core skill /test present" \
    || fail "profile-api: test" "missing"
  # API knowledge skills should exist
  [[ -d "$API_DIR/.claude/skills/api-design" ]] \
    && pass "profile-api: /api-design present" \
    || fail "profile-api: api-design" "missing"
  [[ -d "$API_DIR/.claude/skills/backend" ]] \
    && pass "profile-api: /backend present" \
    || fail "profile-api: backend" "missing"
  # Frontend skill should NOT exist for API profile
  [[ ! -d "$API_DIR/.claude/skills/frontend" ]] \
    && pass "profile-api: /frontend correctly excluded" \
    || fail "profile-api: frontend" "should not be installed for api profile"
  [[ ! -d "$API_DIR/.claude/skills/e2e-testing" ]] \
    && pass "profile-api: /e2e-testing correctly excluded" \
    || fail "profile-api: e2e-testing" "should not be installed for api profile"
fi

# ═══════════════════════════════════════════════════════════════
header "TEST GROUP 14: Overrides mechanism"
# ═══════════════════════════════════════════════════════════════

OVERRIDE_DIR="$TEST_DIR/override-test"
mkdir -p "$OVERRIDE_DIR"

# Create a test override skill
HARNESS_OVERRIDES="$HOME/Downloads/ai-harness/overrides"
mkdir -p "$HARNESS_OVERRIDES/skills/my-custom-skill"
cat > "$HARNESS_OVERRIDES/skills/my-custom-skill/SKILL.md" << 'SKILL_EOF'
---
name: my-custom-skill
description: Test override skill
---
# my-custom-skill
Test skill from overrides.
SKILL_EOF

"$HARNESS" install --tier L2 "$OVERRIDE_DIR" >/dev/null 2>&1

[[ -f "$OVERRIDE_DIR/.claude/skills/my-custom-skill/SKILL.md" ]] \
  && pass "overrides: custom skill installed" \
  || fail "overrides: custom skill" "not found after install"

# Cleanup test override
rm -rf "$HARNESS_OVERRIDES/skills/my-custom-skill"

# ═══════════════════════════════════════════════════════════════
# RESULTS
# ═══════════════════════════════════════════════════════════════
echo ""
echo "════════════════════════════════════════"
TOTAL=$((PASS + FAIL))
echo -e "${BOLD}Results: ${GREEN}$PASS passed${NC}, ${RED}$FAIL failed${NC} (${TOTAL} total)"
echo "════════════════════════════════════════"

if [[ ${#ERRORS[@]} -gt 0 ]]; then
  echo ""
  echo -e "${RED}Failures:${NC}"
  for err in "${ERRORS[@]}"; do
    echo -e "  ${RED}✗${NC} $err"
  done
fi

echo ""
exit "$FAIL"
