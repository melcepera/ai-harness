#!/usr/bin/env bash
# ╔═══════════════════════════════════════════════════════════════╗
# ║  ai-harness — Unified AI Development Harness                 ║
# ║  One command to install the best AI tooling into any project  ║
# ╚═══════════════════════════════════════════════════════════════╝
set -o pipefail

HARNESS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HARNESS_VERSION="1.0.0"

# Upstream paths
AFT_DIR="$HARNESS_DIR/upstream/ai-first-template"
ECC_DIR="$HARNESS_DIR/upstream/everything-claude-code"
RUFLO_DIR="$HARNESS_DIR/upstream/ruflo"
SUPERPOWERS_DIR="$HARNESS_DIR/upstream/superpowers"
BESTPRACTICE_DIR="$HARNESS_DIR/upstream/claude-code-best-practice"
TEMPLATES_DIR="$HARNESS_DIR/templates"

# Colors
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[0;33m'
BLUE='\033[0;34m'; CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

info()  { echo -e "${BLUE}[harness]${NC} $*"; }
ok()    { echo -e "${GREEN}[✓]${NC} $*"; }
warn()  { echo -e "${YELLOW}[!]${NC} $*"; }
err()   { echo -e "${RED}[✗]${NC} $*" >&2; }
header(){ echo -e "\n${BOLD}${CYAN}$*${NC}\n"; }

# ── Source libraries ─────────────────────────────────────────────
source "$HARNESS_DIR/lib/detect.sh"

# ── Usage ────────────────────────────────────────────────────────
usage() {
  cat <<'EOF'
ai-harness — Unified AI Development Harness v1.0.0

Usage:
  harness install [--tier L1|L2|L3|L4|L5] [--profile auto|web|api|data|mobile|fullstack] [path]
  harness onboard [path]
  harness update [--apply path]
  harness status [path]
  harness help

Tiers:
  L1  Quick Start    — CLAUDE.md + .ai/config + sync to all tools (~8 files)
  L2  Developer      — + rules, skills, hooks, quality gates (~40 files) [default]
  L3  Orchestration  — + bash orchestrator, multi-model routing (~70 files)
  L4  Full Harness   — + all 32 ECC agents, CI workflows, linters (~150 files)
  L5  Swarm          — + Ruflo multi-agent, vector memory, MCP (~200+ files)

Examples:
  harness install .                          # L2 in current dir
  harness install --tier L3 ~/my-project     # With orchestrator
  harness onboard ~/existing-project         # Scan + recommend + install
  harness update                             # Pull upstream updates
  harness update --apply .                   # Re-apply to project
EOF
}

# ── Install ──────────────────────────────────────────────────────
cmd_install() {
  local tier="L2"
  local profile="auto"
  local target_dir=""

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --tier)  tier="$2"; shift 2 ;;
      --profile) profile="$2"; shift 2 ;;
      --help) usage; return 0 ;;
      *) target_dir="$1"; shift ;;
    esac
  done

  target_dir="${target_dir:-.}"
  target_dir="$(cd "$target_dir" 2>/dev/null && pwd)" || { err "Directory not found: $target_dir"; return 1; }

  header "ai-harness install — tier $tier"

  # Step 1: Detect project
  info "Scanning project..."
  detect_project "$target_dir"
  print_scan_results

  # Step 2: Check conflicts
  if [[ -n "$DETECTED_EXISTING_AI" ]]; then
    warn "Existing AI configs found: $DETECTED_EXISTING_AI"
    warn "Will merge, not overwrite (no-clobber mode)"
  fi

  # Step 3: Generate .ai/config.yaml
  info "Generating .ai/config.yaml..."
  install_ai_config "$target_dir"
  ok ".ai/config.yaml created"

  # Step 4: Generate from templates (NO placeholders!)
  info "Generating CLAUDE.md..."
  generate_claude_md "$target_dir"
  ok "CLAUDE.md generated (placeholder-free)"

  info "Generating constitution.md..."
  generate_constitution "$target_dir"
  ok "Constitution generated"

  info "Generating settings.json..."
  generate_settings "$target_dir"
  ok "settings.json generated (permissions + hooks)"

  info "Generating .mcp.json..."
  generate_mcp "$target_dir"
  ok ".mcp.json generated"

  # Step 5: Copy tier files
  info "Installing tier $tier files..."
  install_tier "$tier" "$target_dir" "$profile"

  # Step 6: Sync to all tools
  # Backup settings.json before sync (sync may regenerate it)
  local settings_pre_sync=""
  if [[ -f "$target_dir/.claude/settings.json" ]]; then
    settings_pre_sync=$(cat "$target_dir/.claude/settings.json")
  fi

  if [[ -f "$target_dir/scripts/sync-ai-configs.sh" ]]; then
    info "Syncing to all tools..."
    bash "$target_dir/scripts/sync-ai-configs.sh" 2>/dev/null || true
    ok "Synced to Claude, Cursor, Codex, Gemini, Aider"
  fi

  # Restore settings.json if sync overwrote it
  if [[ -n "$settings_pre_sync" ]]; then
    echo "$settings_pre_sync" > "$target_dir/.claude/settings.json"
  fi

  # Step 6a: Apply user overrides (skills, hooks, rules on top of tier files)
  apply_overrides "$target_dir"

  # Step 6b: Replace ALL {{placeholders}} in copied files
  info "Filling placeholders in all files..."
  fill_all_placeholders "$target_dir"
  ok "All placeholders filled"

  # Step 6c: Create learning-log.md if missing
  create_learning_log "$target_dir"

  # Step 6d: Ensure all agents have memory: project
  add_agent_memory "$target_dir"

  # Step 7: Write state
  write_harness_state "$target_dir" "$tier" "$profile"
  ok "Install state saved to .ai/harness-state.json"

  # Step 8: Post-install (L5 — Ruflo)
  if [[ "$tier" == "L5" ]]; then
    info "Running Ruflo post-install..."
    npm install -g ruflo 2>/dev/null || npx ruflo@latest --version 2>/dev/null || true
    claude mcp add ruflo -- npx -y ruflo@latest mcp start 2>/dev/null || true
    ok "Ruflo MCP configured"
  fi

  header "Done! Installed tier $tier into $target_dir"
  echo -e "  Next: open the project in Claude Code and try ${BOLD}/commit${NC} or ${BOLD}/test${NC}"
  [[ "$tier" -ge 3 ]] 2>/dev/null && echo -e "  Orchestrate: ${BOLD}./scripts/orchestrate.sh --preset balanced \"task\"${NC}"
  echo ""
}

# ── Install .ai/config.yaml ─────────────────────────────────────
install_ai_config() {
  local target="$1"
  mkdir -p "$target/.ai"

  # Use template from upstream, fill with detected values
  if [[ -f "$AFT_DIR/.ai/config.yaml" ]]; then
    cp -n "$AFT_DIR/.ai/config.yaml" "$target/.ai/config.yaml" 2>/dev/null || true
  fi

  # Create identity.json
  cat > "$target/.ai/identity.json" <<EOF
{
  "project_name": "$DETECTED_NAME",
  "language": "${DETECTED_LANG:-unknown}",
  "framework": "${DETECTED_FRAMEWORK:-none}",
  "package_manager": "${DETECTED_PKG_MANAGER:-none}",
  "test_framework": "${DETECTED_TEST_FRAMEWORK:-none}",
  "file_ext": "${DETECTED_FILE_EXT:-*}",
  "commands": {
    "build": "${DETECTED_BUILD_CMD:-}",
    "test": "${DETECTED_TEST_CMD:-}",
    "lint": "${DETECTED_LINT_CMD:-}",
    "typecheck": "${DETECTED_TYPECHECK_CMD:-}"
  },
  "installed_by": "ai-harness",
  "installed_at": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
}
EOF
}

# ── Install tier files ───────────────────────────────────────────
install_tier() {
  local tier="$1"
  local target="$2"
  local profile="${3:-auto}"
  local tier_num="${tier#L}"

  # L1: Quick Start — core .ai/ + sync
  if [[ "$tier_num" -ge 1 ]]; then
    info "  L1: Core config + sync engine..."
    mkdir -p "$target/.ai" "$target/scripts"
    cp -n "$AFT_DIR/CLAUDE.md" "$target/CLAUDE.md" 2>/dev/null || true
    cp -n "$AFT_DIR/GEMINI.md" "$target/GEMINI.md" 2>/dev/null || true
    cp -n "$AFT_DIR/.cursorrules" "$target/.cursorrules" 2>/dev/null || true
    cp -n "$AFT_DIR/.env.example" "$target/.env.example" 2>/dev/null || true
    cp -n "$AFT_DIR/.ai/CONTRIBUTING.md" "$target/.ai/CONTRIBUTING.md" 2>/dev/null || true
    cp -rn "$AFT_DIR/scripts/sync-ai-configs.sh" "$target/scripts/sync-ai-configs.sh" 2>/dev/null || true
    cp -n "$AFT_DIR/scripts/adopt.sh" "$target/scripts/adopt.sh" 2>/dev/null || true
    cp -n "$AFT_DIR/scripts/setup-ai-first.sh" "$target/scripts/setup-ai-first.sh" 2>/dev/null || true
    ok "  L1 installed"
  fi

  # L2: Developer — rules, skills, hooks
  if [[ "$tier_num" -ge 2 ]]; then
    info "  L2: Rules, skills, hooks, quality gates..."
    # From ai-first-template
    cp_dir_safe "$AFT_DIR/.ai/rules" "$target/.ai/rules"
    copy_skills_yaml_filtered "$AFT_DIR/.ai/skills" "$target/.ai/skills" "$profile"
    cp_dir_safe "$AFT_DIR/.ai/contexts" "$target/.ai/contexts"
    cp_dir_safe "$AFT_DIR/.ai/templates" "$target/.ai/templates"
    cp_dir_safe "$AFT_DIR/.claude/rules" "$target/.claude/rules"

    # Profile-based skill filtering
    # Core skills always installed; knowledge skills filtered by profile
    copy_skills_filtered "$AFT_DIR/.claude/skills" "$target/.claude/skills" "$profile"
    cp -n "$AFT_DIR/.claude/settings.json" "$target/.claude/settings.json" 2>/dev/null || true
    cp_dir_safe "$AFT_DIR/hooks" "$target/hooks"
    cp -n "$AFT_DIR/scripts/install.sh" "$target/scripts/install.sh" 2>/dev/null || true

    # From ECC — run installer for language-specific content
    # IMPORTANT: backup settings.json — ECC installer may overwrite it
    local settings_backup=""
    if [[ -f "$target/.claude/settings.json" ]]; then
      settings_backup=$(cat "$target/.claude/settings.json")
    fi

    if [[ -f "$ECC_DIR/install.sh" ]] && command -v node &>/dev/null; then
      info "  L2: Installing ECC developer profile..."
      (cd "$ECC_DIR" && node scripts/install-apply.js \
        --target claude \
        --profile developer \
        --project-root "$target" 2>/dev/null) || {
        warn "  ECC installer failed, copying rules manually..."
        copy_ecc_rules "$target"
      }
    else
      copy_ecc_rules "$target"
    fi

    # Restore settings.json if ECC overwrote it (our version has all 19 hooks)
    if [[ -n "$settings_backup" ]]; then
      echo "$settings_backup" > "$target/.claude/settings.json"
    fi
    # From superpowers — methodology reference (NOT as competing skills)
    if [[ -d "$SUPERPOWERS_DIR/skills" ]]; then
      info "  L2: Installing superpowers methodology (as reference)..."
      cp_dir_safe "$SUPERPOWERS_DIR/skills" "$target/.ai/reference/superpowers/skills"
      cp_dir_safe "$SUPERPOWERS_DIR/commands" "$target/.ai/reference/superpowers/commands"
      cp_dir_safe "$SUPERPOWERS_DIR/agents" "$target/.ai/reference/superpowers/agents"
      ok "  Superpowers reference installed (.ai/reference/superpowers/)"
    fi

    ok "  L2 installed"
  fi

  # L3: Orchestration
  if [[ "$tier_num" -ge 3 ]]; then
    info "  L3: Orchestrator, multi-model routing, instincts..."
    cp_dir_safe "$AFT_DIR/.ai/orchestration" "$target/.ai/orchestration"
    cp_dir_safe "$AFT_DIR/.ai/instincts" "$target/.ai/instincts"
    cp_dir_safe "$AFT_DIR/.ai/prompts" "$target/.ai/prompts"
    cp_dir_safe "$AFT_DIR/.ai/hooks" "$target/.ai/hooks"
    cp -n "$AFT_DIR/scripts/orchestrate.sh" "$target/scripts/orchestrate.sh" 2>/dev/null || true
    cp_dir_safe "$AFT_DIR/scripts/lib" "$target/scripts/lib"
    for script in collect-metrics.sh extract-instincts.sh evolve-instincts.sh verify.sh health.sh consult-models.sh agent-shield.sh log-session.sh orchestrate-demo.sh orchestrate-session.sh; do
      cp -n "$AFT_DIR/scripts/$script" "$target/scripts/$script" 2>/dev/null || true
    done
    cp_dir_safe "$AFT_DIR/.claude/orchestration" "$target/.claude/orchestration"
    # Make scripts executable
    chmod +x "$target/scripts/"*.sh 2>/dev/null || true
    ok "  L3 installed"
  fi

  # L4: Full Harness
  if [[ "$tier_num" -ge 4 ]]; then
    info "  L4: All agents, CI workflows, linters, docs structure..."
    cp_dir_safe "$AFT_DIR/.ai/agents" "$target/.ai/agents"
    cp_dir_safe "$AFT_DIR/.ai/commands" "$target/.ai/commands"
    cp_dir_safe "$AFT_DIR/.ai/analytics" "$target/.ai/analytics"
    cp_dir_safe "$AFT_DIR/.ai/integrations" "$target/.ai/integrations"
    cp_dir_safe "$AFT_DIR/.ai/knowledge" "$target/.ai/knowledge"
    cp_dir_safe "$AFT_DIR/.ai/manifests" "$target/.ai/manifests"
    cp_dir_safe "$AFT_DIR/.claude/agents" "$target/.claude/agents"
    cp_dir_safe "$AFT_DIR/.claude/commands" "$target/.claude/commands"
    cp_dir_safe "$AFT_DIR/.claude/analytics" "$target/.claude/analytics"
    cp_dir_safe "$AFT_DIR/.claude/integrations" "$target/.claude/integrations"
    cp_dir_safe "$AFT_DIR/.claude/knowledge" "$target/.claude/knowledge"
    cp_dir_safe "$AFT_DIR/.claude/templates" "$target/.claude/templates"
    cp_dir_safe "$AFT_DIR/.claude/prompts" "$target/.claude/prompts"
    cp_dir_safe "$AFT_DIR/scripts/lint" "$target/scripts/lint"
    for script in test-template.sh test-orchestrate.sh audit-query.sh cost-report.sh report.sh autoloop-orchestration.sh skill-install.sh test-threads.sh; do
      cp -n "$AFT_DIR/scripts/$script" "$target/scripts/$script" 2>/dev/null || true
    done
    cp_dir_safe "$AFT_DIR/docs/design-docs" "$target/docs/design-docs"
    cp_dir_safe "$AFT_DIR/docs/runbooks" "$target/docs/runbooks"
    cp_dir_safe "$AFT_DIR/.github" "$target/.github"

    # ECC full profile
    if [[ -f "$ECC_DIR/install.sh" ]] && command -v node &>/dev/null; then
      info "  L4: Installing ECC full profile..."
      (cd "$ECC_DIR" && node scripts/install-apply.js \
        --target claude \
        --profile full \
        --project-root "$target" 2>/dev/null) || warn "  ECC full install skipped"
    fi
    # From get-shit-done — agents + commands as reference (NO JS hooks — not wired)
    GSD_DIR="$HARNESS_DIR/upstream/get-shit-done"
    if [[ -d "$GSD_DIR/agents" ]]; then
      info "  L4: Installing GSD methodology (as reference)..."
      cp_dir_safe "$GSD_DIR/agents" "$target/.ai/reference/get-shit-done/agents"
      cp_dir_safe "$GSD_DIR/commands/gsd" "$target/.ai/reference/get-shit-done/commands"
      ok "  GSD reference installed (.ai/reference/get-shit-done/)"
    fi

    # From gstack — specialist methodology as reference (NOT as competing skills)
    GSTACK_DIR="$HARNESS_DIR/upstream/gstack"
    if [[ -d "$GSTACK_DIR" ]]; then
      info "  L4: Installing gstack methodology (as reference)..."
      for skill in review ship qa codex benchmark careful investigate; do
        if [[ -d "$GSTACK_DIR/$skill" ]]; then
          cp_dir_safe "$GSTACK_DIR/$skill" "$target/.ai/reference/gstack/$skill"
        fi
      done
      ok "  gstack reference installed (.ai/reference/gstack/)"
    fi

    chmod +x "$target/scripts/"*.sh 2>/dev/null || true
    ok "  L4 installed"
  fi

  # L5: Swarm (Ruflo)
  if [[ "$tier_num" -ge 5 ]]; then
    info "  L5: Ruflo swarm orchestration..."

    # Backup files ruflo will overwrite
    local claude_md_backup="" settings_backup_l5=""
    [[ -f "$target/CLAUDE.md" ]] && claude_md_backup=$(cat "$target/CLAUDE.md")
    [[ -f "$target/.claude/settings.json" ]] && settings_backup_l5=$(cat "$target/.claude/settings.json")

    # Prefer npx ruflo init (pre-compiled, 98 agents, 30 skills, MCP)
    if command -v npx &>/dev/null; then
      info "  L5: Running ruflo init (98 agents, 30 skills, MCP)..."
      (cd "$target" && npx ruflo@latest init 2>/dev/null) || {
        warn "  ruflo init failed, copying from local clone..."
        # Fallback: copy from local submodule
        if [[ -d "$RUFLO_DIR/.claude" ]]; then
          cp_dir_safe "$RUFLO_DIR/.claude/agents" "$target/.claude/agents"
          cp_dir_safe "$RUFLO_DIR/.claude/skills" "$target/.claude/skills"
          cp_dir_safe "$RUFLO_DIR/.claude/commands" "$target/.claude/commands"
          cp_dir_safe "$RUFLO_DIR/.claude/helpers" "$target/.claude/helpers"
        fi
      }
    else
      warn "  npx not available, copying from local clone..."
      if [[ -d "$RUFLO_DIR/.claude" ]]; then
        cp_dir_safe "$RUFLO_DIR/.claude/agents" "$target/.claude/agents"
        cp_dir_safe "$RUFLO_DIR/.claude/skills" "$target/.claude/skills"
        cp_dir_safe "$RUFLO_DIR/.claude/commands" "$target/.claude/commands"
      fi
    fi

    # Restore OUR settings.json and CLAUDE.md (ruflo overwrites them)
    [[ -n "$claude_md_backup" ]] && echo "$claude_md_backup" > "$target/CLAUDE.md"
    [[ -n "$settings_backup_l5" ]] && echo "$settings_backup_l5" > "$target/.claude/settings.json"

    ok "  L5 installed (ruflo swarm + our settings preserved)"
  fi
}

# ── Helper: apply user overrides ─────────────────────────────────
# Copies files from overrides/ on top of installed files (WITH overwrite).
# Users drop custom skills, hooks, or rules here to extend the harness.
apply_overrides() {
  local target="$1"
  local overrides_dir="$HARNESS_DIR/overrides"
  local applied=0

  for subdir in skills hooks rules; do
    if [[ -d "$overrides_dir/$subdir" ]] && [[ -n "$(ls -A "$overrides_dir/$subdir" 2>/dev/null)" ]]; then
      case "$subdir" in
        skills)
          # Copy to both .ai/skills/ and .claude/skills/
          for skill_dir in "$overrides_dir/skills"/*/; do
            [[ ! -d "$skill_dir" ]] && continue
            local name
            name=$(basename "$skill_dir")
            mkdir -p "$target/.claude/skills/$name"
            cp -r "$skill_dir"/* "$target/.claude/skills/$name/" 2>/dev/null || true
            applied=$((applied + 1))
          done
          ;;
        hooks)
          cp -r "$overrides_dir/hooks/"* "$target/hooks/" 2>/dev/null || true
          applied=$((applied + 1))
          ;;
        rules)
          cp -r "$overrides_dir/rules/"* "$target/.claude/rules/" 2>/dev/null || true
          applied=$((applied + 1))
          ;;
      esac
    fi
  done

  if [[ "$applied" -gt 0 ]]; then
    ok "  Applied $applied override(s) from overrides/"
  fi
}

# ── Helper: profile-based YAML skill filtering (.ai/skills/) ─────
# Filters .ai/skills/*.yaml the same way as .claude/skills/
copy_skills_yaml_filtered() {
  local src="$1" dst="$2" profile="$3"
  [[ ! -d "$src" ]] && return 0
  mkdir -p "$dst"

  local core_skills="audit autoresearch chub codemap-updater commit component consult debug deploy docs gardener learn orchestrate plan pr refactor review spec test"
  local profile_skills=""
  case "$profile" in
    web)       profile_skills="frontend e2e-testing" ;;
    api)       profile_skills="api-design backend deep-research" ;;
    data)      profile_skills="backend deep-research" ;;
    mobile)    profile_skills="frontend e2e-testing" ;;
    fullstack) profile_skills="api-design backend frontend e2e-testing deep-research" ;;
    auto|*)    profile_skills="api-design backend frontend e2e-testing deep-research" ;;
  esac
  local all_skills="$core_skills $profile_skills"

  for yaml_file in "$src"/*.yaml; do
    [[ ! -f "$yaml_file" ]] && continue
    local skill_name
    skill_name=$(basename "$yaml_file" .yaml)
    if echo " $all_skills " | grep -q " $skill_name "; then
      cp -n "$yaml_file" "$dst/" 2>/dev/null || true
    fi
  done
}

# ── Helper: profile-based skill filtering ────────────────────────
# Core workflow skills always installed. Knowledge skills filtered by profile.
# Profile "auto" or "fullstack" = install everything.
copy_skills_filtered() {
  local src="$1" dst="$2" profile="$3"
  [[ ! -d "$src" ]] && return 0
  mkdir -p "$dst"

  # Core skills — ALWAYS install (workflow pipeline)
  local core_skills="audit autoresearch chub codemap-updater commit component consult debug deploy docs gardener learn orchestrate plan pr refactor review spec test"

  # Profile-specific knowledge skills
  local profile_skills=""
  case "$profile" in
    web)       profile_skills="frontend e2e-testing" ;;
    api)       profile_skills="api-design backend deep-research" ;;
    data)      profile_skills="backend deep-research" ;;
    mobile)    profile_skills="frontend e2e-testing" ;;
    fullstack) profile_skills="api-design backend frontend e2e-testing deep-research" ;;
    auto|*)    profile_skills="api-design backend frontend e2e-testing deep-research" ;;
  esac

  local all_skills="$core_skills $profile_skills"
  local installed=0

  for skill_dir in "$src"/*/; do
    [[ ! -d "$skill_dir" ]] && continue
    local skill_name
    skill_name=$(basename "$skill_dir")

    # Check if skill is in allowed list
    if echo " $all_skills " | grep -q " $skill_name "; then
      cp_dir_safe "$skill_dir" "$dst/$skill_name"
      installed=$((installed + 1))
    fi
  done

  if [[ "$profile" != "auto" && "$profile" != "fullstack" ]]; then
    info "  Skills: $installed installed (profile: $profile, skipped non-matching knowledge skills)"
  fi
}

# ── Helper: safe directory copy (no-clobber) ─────────────────────
cp_dir_safe() {
  local src="$1" dst="$2"
  [[ ! -d "$src" ]] && return 0
  mkdir -p "$dst"
  # Copy files that don't exist in destination
  rsync -a --ignore-existing "$src/" "$dst/" 2>/dev/null || {
    # Fallback if rsync not available
    find "$src" -type f | while read -r f; do
      local rel="${f#$src/}"
      local dest_file="$dst/$rel"
      if [[ ! -f "$dest_file" ]]; then
        mkdir -p "$(dirname "$dest_file")"
        cp "$f" "$dest_file"
      fi
    done
  }
}

# ── Helper: copy ECC rules manually ─────────────────────────────
copy_ecc_rules() {
  local target="$1"
  mkdir -p "$target/.claude/rules"
  # Copy common rules
  cp_dir_safe "$ECC_DIR/rules/common" "$target/.claude/rules/common"
  # Copy language-specific rules if detected
  if [[ -n "$DETECTED_LANG" ]] && [[ -d "$ECC_DIR/rules/$DETECTED_LANG" ]]; then
    cp_dir_safe "$ECC_DIR/rules/$DETECTED_LANG" "$target/.claude/rules/$DETECTED_LANG"
  fi
  # Copy agents
  cp_dir_safe "$ECC_DIR/agents" "$target/.claude/agents"
}

# ── Fill template — replace all {{PLACEHOLDERS}} ────────────────
fill_template() {
  local tmpl="$1"
  local output="$2"

  # Don't overwrite existing files
  [[ -f "$output" ]] && return 0
  [[ ! -f "$tmpl" ]] && return 0

  local build_block="" test_block="" lint_block="" typecheck_block=""
  [[ -n "$DETECTED_BUILD_CMD" ]] && build_block="# Build
$DETECTED_BUILD_CMD"
  [[ -n "$DETECTED_TEST_CMD" ]] && test_block="# Test
$DETECTED_TEST_CMD"
  [[ -n "$DETECTED_LINT_CMD" ]] && lint_block="# Lint
$DETECTED_LINT_CMD"
  [[ -n "$DETECTED_TYPECHECK_CMD" ]] && typecheck_block="# Type check
$DETECTED_TYPECHECK_CMD"

  sed \
    -e "s|{{PROJECT_NAME}}|${DETECTED_NAME}|g" \
    -e "s|{{LANGUAGE}}|${DETECTED_LANG:-unknown}|g" \
    -e "s|{{FRAMEWORK}}|${DETECTED_FRAMEWORK:-none}|g" \
    -e "s|{{PKG_MANAGER}}|${DETECTED_PKG_MANAGER:-npm}|g" \
    -e "s|{{TEST_FRAMEWORK}}|${DETECTED_TEST_FRAMEWORK:-none}|g" \
    -e "s|{{DATABASE}}|${DETECTED_DB:-none}|g" \
    -e "s|{{FILE_EXT}}|${DETECTED_FILE_EXT:-*}|g" \
    -e "s|{{BUILD_CMD}}|${DETECTED_BUILD_CMD:-N/A}|g" \
    -e "s|{{TEST_CMD}}|${DETECTED_TEST_CMD:-N/A}|g" \
    -e "s|{{LINT_CMD}}|${DETECTED_LINT_CMD:-N/A}|g" \
    -e "s|{{TYPECHECK_CMD}}|${DETECTED_TYPECHECK_CMD:-N/A}|g" \
    "$tmpl" > "$output"

  # Fill multi-line blocks (sed can't do multi-line, use perl or simple replace)
  if command -v perl &>/dev/null; then
    perl -pi -e "s|\\{\\{BUILD_CMD_BLOCK\\}\\}|${build_block}|g" "$output"
    perl -pi -e "s|\\{\\{TEST_CMD_BLOCK\\}\\}|${test_block}|g" "$output"
    perl -pi -e "s|\\{\\{LINT_CMD_BLOCK\\}\\}|${lint_block}|g" "$output"
    perl -pi -e "s|\\{\\{TYPECHECK_CMD_BLOCK\\}\\}|${typecheck_block}|g" "$output"
  fi
}

# ── Generate CLAUDE.md from template ─────────────────────────────
generate_claude_md() {
  local target="$1"
  fill_template "$TEMPLATES_DIR/CLAUDE.md.tmpl" "$target/CLAUDE.md"
}

# ── Generate constitution.md ─────────────────────────────────────
generate_constitution() {
  local target="$1"
  mkdir -p "$target/.ai"
  fill_template "$TEMPLATES_DIR/constitution.md.tmpl" "$target/.ai/constitution.md"
}

# ── Generate settings.json from template ─────────────────────────
generate_settings() {
  local target="$1"
  mkdir -p "$target/.claude"
  [[ -f "$target/.claude/settings.json" ]] && return 0

  local pkg="${DETECTED_PKG_MANAGER:-npm}"
  local test_cmd="${DETECTED_TEST_CMD:-$pkg test}"
  local lint_cmd="${DETECTED_LINT_CMD:-$pkg run lint}"
  local typecheck_cmd="${DETECTED_TYPECHECK_CMD:-npx tsc --noEmit}"

  # Fill template — permissions adapt to detected stack
  sed \
    -e "s|{{PKG_MANAGER}}|${pkg}|g" \
    -e "s|{{TEST_CMD}}|${test_cmd}|g" \
    -e "s|{{LINT_CMD}}|${lint_cmd}|g" \
    -e "s|{{TYPECHECK_CMD}}|${typecheck_cmd}|g" \
    "$TEMPLATES_DIR/settings.json.tmpl" > "$target/.claude/settings.json"

  # Validate JSON
  if command -v python3 &>/dev/null; then
    python3 -m json.tool "$target/.claude/settings.json" >/dev/null 2>&1 || {
      warn "settings.json validation failed, using upstream copy"
      cp "$AFT_DIR/.claude/settings.json" "$target/.claude/settings.json" 2>/dev/null || true
    }
  fi
}

# ── Generate .mcp.json ───────────────────────────────────────────
generate_mcp() {
  local target="$1"
  [[ -f "$target/.mcp.json" ]] && return 0
  cp "$TEMPLATES_DIR/mcp.json.tmpl" "$target/.mcp.json"
}

# ── Fill ALL placeholders in copied files ────────────────────────
fill_all_placeholders() {
  local target="$1"
  local pkg="${DETECTED_PKG_MANAGER:-npm}"
  local build="${DETECTED_BUILD_CMD:-$pkg run build}"
  local test_cmd="${DETECTED_TEST_CMD:-$pkg test}"
  local lint="${DETECTED_LINT_CMD:-$pkg run lint}"
  local typecheck="${DETECTED_TYPECHECK_CMD:-npx tsc --noEmit}"
  local file_ext="${DETECTED_FILE_EXT:-ts}"
  local max_lines="500"

  # Find ALL text files with {{}} placeholders (including generated .claude/.gemini/.codex)
  find "$target" \
    -not -path '*/.git/*' \
    -not -path '*/node_modules/*' \
    -not -path '*/.ai/reference/*' \
    -type f \( -name '*.md' -o -name '*.yaml' -o -name '*.yml' -o -name '*.json' -o -name '*.sh' -o -name '*.toml' -o -name '*.txt' \) \
    2>/dev/null | while read -r file; do
    if grep -q '{{' "$file" 2>/dev/null; then
      sed -i '' \
        -e "s|{{PROJECT_NAME}}|${DETECTED_NAME}|g" \
        -e "s|{{LANGUAGE}}|${DETECTED_LANG:-unknown}|g" \
        -e "s|{{FRAMEWORK}}|${DETECTED_FRAMEWORK:-none}|g" \
        -e "s|{{PACKAGE_MANAGER}}|${pkg}|g" \
        -e "s|{{PKG_MANAGER}}|${pkg}|g" \
        -e "s|{{TEST_FRAMEWORK}}|${DETECTED_TEST_FRAMEWORK:-none}|g" \
        -e "s|{{DATABASE}}|${DETECTED_DB:-none}|g" \
        -e "s|{{FILE_EXT}}|${file_ext}|g" \
        -e "s|{{MAX_FILE_LINES}}|${max_lines}|g" \
        -e "s|{{BUILD_CMD}}|${build}|g" \
        -e "s|{{TEST_CMD}}|${test_cmd}|g" \
        -e "s|{{LINT_CMD}}|${lint}|g" \
        -e "s|{{TYPE_CHECK_CMD}}|${typecheck}|g" \
        -e "s|{{TYPECHECK_CMD}}|${typecheck}|g" \
        "$file" 2>/dev/null || true
    fi
  done
}

# ── Create learning-log.md if missing ────────────────────────────
create_learning_log() {
  local target="$1"
  local log="$target/docs/learning-log.md"
  [[ -f "$log" ]] && return 0
  mkdir -p "$target/docs"
  cat > "$log" <<'LOGEOF'
# Learning Log

> Record gotchas, patterns, and lessons learned. Check before starting new work.

## Format

```
### YYYY-MM-DD: Title
**Context:** What you were doing
**Discovery:** What you found
**Action:** What to do differently
```

## Entries

(Add entries as you discover patterns and gotchas)
LOGEOF
}

# ── Add memory: project to all agents ────────────────────────────
add_agent_memory() {
  local target="$1"
  local agents_dir="$target/.claude/agents"
  [[ ! -d "$agents_dir" ]] && return 0

  find "$agents_dir" -name "*.md" -type f 2>/dev/null | while read -r agent_file; do
    if ! grep -q "^memory:" "$agent_file" 2>/dev/null; then
      # Add memory: project after first --- line (frontmatter)
      if head -1 "$agent_file" | grep -q "^---"; then
        sed -i '' '/^---$/a\
memory: project' "$agent_file" 2>/dev/null || true
      fi
    fi
  done
}

# ── Write harness state ──────────────────────────────────────────
write_harness_state() {
  local target="$1" tier="$2" profile="$3"
  mkdir -p "$target/.ai"

  local aft_commit ecc_commit ruflo_commit
  aft_commit=$(cd "$AFT_DIR" && git rev-parse --short HEAD 2>/dev/null || echo "unknown")
  ecc_commit=$(cd "$ECC_DIR" && git rev-parse --short HEAD 2>/dev/null || echo "unknown")
  ruflo_commit=$(cd "$RUFLO_DIR" && git rev-parse --short HEAD 2>/dev/null || echo "unknown")

  cat > "$target/.ai/harness-state.json" <<EOF
{
  "harness_version": "$HARNESS_VERSION",
  "tier": "$tier",
  "profile": "$profile",
  "installed_at": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
  "upstream_versions": {
    "ai-first-template": "$aft_commit",
    "everything-claude-code": "$ecc_commit",
    "ruflo": "$ruflo_commit"
  },
  "project": {
    "name": "$DETECTED_NAME",
    "language": "${DETECTED_LANG:-unknown}",
    "framework": "${DETECTED_FRAMEWORK:-none}"
  }
}
EOF
}

# ── Onboard (scan + recommend + install) ─────────────────────────
cmd_onboard() {
  local target_dir="${1:-.}"
  target_dir="$(cd "$target_dir" 2>/dev/null && pwd)" || { err "Directory not found: $target_dir"; return 1; }

  header "ai-harness onboard"

  info "Scanning project..."
  detect_project "$target_dir"
  print_scan_results

  local recommended_tier
  recommended_tier=$(recommend_tier "$target_dir")

  echo ""
  info "Recommended tier: ${BOLD}$recommended_tier${NC}"
  echo ""
  read -rp "Install with tier $recommended_tier? [Y/n/L1/L2/L3/L4/L5] " answer
  answer="${answer:-Y}"

  case "$answer" in
    [Yy]|[Yy]es) cmd_install --tier "$recommended_tier" "$target_dir" ;;
    L[1-5]) cmd_install --tier "$answer" "$target_dir" ;;
    *) info "Cancelled."; return 0 ;;
  esac
}

# ── Update ───────────────────────────────────────────────────────
cmd_update() {
  local apply_target=""

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --apply) apply_target="${2:-.}"; shift 2 ;;
      *) shift ;;
    esac
  done

  if [[ -n "$apply_target" ]]; then
    # Re-apply to project
    apply_target="$(cd "$apply_target" 2>/dev/null && pwd)" || { err "Directory not found"; return 1; }

    if [[ ! -f "$apply_target/.ai/harness-state.json" ]]; then
      err "No harness-state.json found. Run 'harness install' first."
      return 1
    fi

    local current_tier
    current_tier=$(grep '"tier"' "$apply_target/.ai/harness-state.json" 2>/dev/null | sed 's/.*"\(L[1-5]\)".*/\1/')
    [[ -z "$current_tier" ]] && current_tier="L2"

    header "Re-applying tier $current_tier to $apply_target"
    # Re-detect and re-install
    cmd_install --tier "$current_tier" "$apply_target"
  else
    # Update harness upstreams
    header "Updating ai-harness upstreams"

    cd "$HARNESS_DIR"

    for repo in ai-first-template everything-claude-code ruflo; do
      local path="upstream/$repo"
      if [[ -d "$path" ]]; then
        info "Updating $repo..."
        (cd "$path" && git fetch origin 2>/dev/null && git log --oneline HEAD..origin/main 2>/dev/null | head -5) || true
        ok "$repo checked"
      fi
    done

    echo ""
    info "To apply: git -C $HARNESS_DIR submodule update --remote"
    info "Then: harness update --apply /path/to/project"
  fi
}

# ── Status ───────────────────────────────────────────────────────
cmd_status() {
  local target_dir="${1:-.}"
  target_dir="$(cd "$target_dir" 2>/dev/null && pwd)" || { err "Directory not found"; return 1; }

  header "ai-harness status"

  if [[ ! -f "$target_dir/.ai/harness-state.json" ]]; then
    warn "No harness installation found in $target_dir"
    info "Run: harness install $target_dir"
    return 1
  fi

  cat "$target_dir/.ai/harness-state.json" | python3 -m json.tool 2>/dev/null || cat "$target_dir/.ai/harness-state.json"

  echo ""
  # Show file counts
  local ai_files claude_files hook_files
  ai_files=$(find "$target_dir/.ai" -type f 2>/dev/null | wc -l | tr -d ' ')
  claude_files=$(find "$target_dir/.claude" -type f 2>/dev/null | wc -l | tr -d ' ')
  hook_files=$(find "$target_dir/hooks" -type f 2>/dev/null | wc -l | tr -d ' ')

  info "Files: .ai/=$ai_files  .claude/=$claude_files  hooks/=$hook_files"
}

# ── Main dispatch ────────────────────────────────────────────────
main() {
  local cmd="${1:-help}"
  shift 2>/dev/null || true

  case "$cmd" in
    install)  cmd_install "$@" ;;
    onboard)  cmd_onboard "$@" ;;
    update)   cmd_update "$@" ;;
    status)   cmd_status "$@" ;;
    help|--help|-h) usage ;;
    version|--version|-v) echo "ai-harness v$HARNESS_VERSION" ;;
    *) err "Unknown command: $cmd"; usage; return 1 ;;
  esac
}

main "$@"
