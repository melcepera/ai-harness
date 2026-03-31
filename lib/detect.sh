#!/usr/bin/env bash
# detect.sh — Project scanner for ai-harness
# Detects language, framework, package manager, tests, CI, existing AI configs
# Usage: source lib/detect.sh; detect_project /path/to/project

detect_project() {
  local project_dir="${1:-.}"
  project_dir="$(cd "$project_dir" && pwd)"

  # Results (exported as globals)
  DETECTED_NAME=""
  DETECTED_LANG=""
  DETECTED_FRAMEWORK=""
  DETECTED_PKG_MANAGER=""
  DETECTED_TEST_FRAMEWORK=""
  DETECTED_CI=""
  DETECTED_DB=""
  DETECTED_EXISTING_AI=""
  DETECTED_BUILD_CMD=""
  DETECTED_TEST_CMD=""
  DETECTED_LINT_CMD=""
  DETECTED_TYPECHECK_CMD=""
  DETECTED_FILE_EXT=""

  # --- Project name ---
  if [[ -f "$project_dir/package.json" ]]; then
    DETECTED_NAME=$(python3 -c "import json; print(json.load(open('$project_dir/package.json')).get('name',''))" 2>/dev/null || grep -m1 '"name"' "$project_dir/package.json" 2>/dev/null | sed 's/.*"name" *: *"\([^"]*\)".*/\1/')
  fi
  [[ -z "$DETECTED_NAME" ]] && DETECTED_NAME=$(basename "$project_dir")

  # --- Language detection ---
  if [[ -f "$project_dir/tsconfig.json" ]]; then
    DETECTED_LANG="typescript"
    DETECTED_FILE_EXT="ts"
    DETECTED_TYPECHECK_CMD="npx tsc --noEmit"
  elif [[ -f "$project_dir/package.json" ]]; then
    DETECTED_LANG="javascript"
    DETECTED_FILE_EXT="js"
  elif [[ -f "$project_dir/pyproject.toml" ]] || [[ -f "$project_dir/setup.py" ]] || [[ -f "$project_dir/requirements.txt" ]]; then
    DETECTED_LANG="python"
    DETECTED_FILE_EXT="py"
  elif [[ -f "$project_dir/go.mod" ]]; then
    DETECTED_LANG="go"
    DETECTED_FILE_EXT="go"
    DETECTED_BUILD_CMD="go build ./..."
    DETECTED_TEST_CMD="go test ./..."
    DETECTED_LINT_CMD="golangci-lint run"
  elif [[ -f "$project_dir/Cargo.toml" ]]; then
    DETECTED_LANG="rust"
    DETECTED_FILE_EXT="rs"
    DETECTED_BUILD_CMD="cargo build"
    DETECTED_TEST_CMD="cargo test"
    DETECTED_LINT_CMD="cargo clippy"
  elif [[ -f "$project_dir/build.gradle" ]] || [[ -f "$project_dir/build.gradle.kts" ]]; then
    DETECTED_LANG="java"
    DETECTED_FILE_EXT="java"
    DETECTED_BUILD_CMD="./gradlew build"
    DETECTED_TEST_CMD="./gradlew test"
  elif ls "$project_dir"/*.swift &>/dev/null || [[ -f "$project_dir/Package.swift" ]]; then
    DETECTED_LANG="swift"
    DETECTED_FILE_EXT="swift"
    DETECTED_BUILD_CMD="swift build"
    DETECTED_TEST_CMD="swift test"
  fi

  # --- Package manager (JS/TS) ---
  if [[ "$DETECTED_LANG" == "typescript" ]] || [[ "$DETECTED_LANG" == "javascript" ]]; then
    if [[ -f "$project_dir/bun.lockb" ]] || [[ -f "$project_dir/bun.lock" ]]; then
      DETECTED_PKG_MANAGER="bun"
    elif [[ -f "$project_dir/pnpm-lock.yaml" ]]; then
      DETECTED_PKG_MANAGER="pnpm"
    elif [[ -f "$project_dir/yarn.lock" ]]; then
      DETECTED_PKG_MANAGER="yarn"
    else
      DETECTED_PKG_MANAGER="npm"
    fi
  elif [[ "$DETECTED_LANG" == "python" ]]; then
    if [[ -f "$project_dir/poetry.lock" ]]; then
      DETECTED_PKG_MANAGER="poetry"
    elif [[ -f "$project_dir/Pipfile" ]]; then
      DETECTED_PKG_MANAGER="pipenv"
    elif [[ -f "$project_dir/uv.lock" ]]; then
      DETECTED_PKG_MANAGER="uv"
    else
      DETECTED_PKG_MANAGER="pip"
    fi
  fi

  # --- Framework detection ---
  if [[ -f "$project_dir/package.json" ]]; then
    local pkg
    pkg=$(cat "$project_dir/package.json" 2>/dev/null)
    if echo "$pkg" | grep -q '"next"'; then DETECTED_FRAMEWORK="nextjs"
    elif echo "$pkg" | grep -q '"nuxt"'; then DETECTED_FRAMEWORK="nuxt"
    elif echo "$pkg" | grep -q '"@angular/core"'; then DETECTED_FRAMEWORK="angular"
    elif echo "$pkg" | grep -q '"svelte"'; then DETECTED_FRAMEWORK="svelte"
    elif echo "$pkg" | grep -q '"vue"'; then DETECTED_FRAMEWORK="vue"
    elif echo "$pkg" | grep -q '"react"'; then DETECTED_FRAMEWORK="react"
    elif echo "$pkg" | grep -q '"express"'; then DETECTED_FRAMEWORK="express"
    elif echo "$pkg" | grep -q '"@nestjs/core"'; then DETECTED_FRAMEWORK="nestjs"
    elif echo "$pkg" | grep -q '"fastify"'; then DETECTED_FRAMEWORK="fastify"
    elif echo "$pkg" | grep -q '"hono"'; then DETECTED_FRAMEWORK="hono"
    fi
  elif [[ -f "$project_dir/pyproject.toml" ]]; then
    local pyproj
    pyproj=$(cat "$project_dir/pyproject.toml" 2>/dev/null)
    if echo "$pyproj" | grep -qi 'django'; then DETECTED_FRAMEWORK="django"
    elif echo "$pyproj" | grep -qi 'fastapi'; then DETECTED_FRAMEWORK="fastapi"
    elif echo "$pyproj" | grep -qi 'flask'; then DETECTED_FRAMEWORK="flask"
    fi
  fi

  # --- Test framework ---
  if [[ -f "$project_dir/package.json" ]]; then
    local pkg
    pkg=$(cat "$project_dir/package.json" 2>/dev/null)
    if echo "$pkg" | grep -q '"vitest"'; then
      DETECTED_TEST_FRAMEWORK="vitest"
      DETECTED_TEST_CMD="${DETECTED_PKG_MANAGER:-npm} test -- --run"
    elif echo "$pkg" | grep -q '"jest"'; then
      DETECTED_TEST_FRAMEWORK="jest"
      DETECTED_TEST_CMD="${DETECTED_PKG_MANAGER:-npm} test"
    elif echo "$pkg" | grep -q '"mocha"'; then
      DETECTED_TEST_FRAMEWORK="mocha"
      DETECTED_TEST_CMD="${DETECTED_PKG_MANAGER:-npm} test"
    fi
  elif [[ "$DETECTED_LANG" == "python" ]]; then
    if [[ -f "$project_dir/pytest.ini" ]] || [[ -f "$project_dir/conftest.py" ]] || grep -q 'pytest' "$project_dir/pyproject.toml" 2>/dev/null; then
      DETECTED_TEST_FRAMEWORK="pytest"
      DETECTED_TEST_CMD="pytest -x --tb=short"
    fi
  fi

  # --- Build command (JS/TS fallback) ---
  if [[ -z "$DETECTED_BUILD_CMD" ]] && [[ -f "$project_dir/package.json" ]]; then
    if grep -q '"build"' "$project_dir/package.json" 2>/dev/null; then
      DETECTED_BUILD_CMD="${DETECTED_PKG_MANAGER:-npm} run build"
    fi
  fi

  # --- Lint command ---
  if [[ -z "$DETECTED_LINT_CMD" ]] && [[ -f "$project_dir/package.json" ]]; then
    if grep -q '"lint"' "$project_dir/package.json" 2>/dev/null; then
      DETECTED_LINT_CMD="${DETECTED_PKG_MANAGER:-npm} run lint"
    fi
  fi

  # --- CI detection ---
  if [[ -d "$project_dir/.github/workflows" ]]; then DETECTED_CI="github-actions"
  elif [[ -f "$project_dir/.gitlab-ci.yml" ]]; then DETECTED_CI="gitlab-ci"
  elif [[ -f "$project_dir/Jenkinsfile" ]]; then DETECTED_CI="jenkins"
  elif [[ -f "$project_dir/.circleci/config.yml" ]]; then DETECTED_CI="circleci"
  fi

  # --- Database detection ---
  if [[ -f "$project_dir/package.json" ]]; then
    local pkg
    pkg=$(cat "$project_dir/package.json" 2>/dev/null)
    if echo "$pkg" | grep -q '"prisma"'; then DETECTED_DB="prisma"
    elif echo "$pkg" | grep -q '"typeorm"'; then DETECTED_DB="typeorm"
    elif echo "$pkg" | grep -q '"drizzle"'; then DETECTED_DB="drizzle"
    elif echo "$pkg" | grep -q '"mongoose"'; then DETECTED_DB="mongodb"
    elif echo "$pkg" | grep -q '"pg"'; then DETECTED_DB="postgresql"
    elif echo "$pkg" | grep -q '"mysql2"'; then DETECTED_DB="mysql"
    fi
  fi

  # --- Existing AI config detection ---
  local existing=()
  [[ -d "$project_dir/.claude" ]] && existing+=("claude")
  [[ -f "$project_dir/CLAUDE.md" ]] && existing+=("CLAUDE.md")
  [[ -f "$project_dir/.cursorrules" ]] && existing+=("cursorrules")
  [[ -d "$project_dir/.ai" ]] && existing+=("ai-config")
  [[ -d "$project_dir/.codex" ]] && existing+=("codex")
  [[ -f "$project_dir/GEMINI.md" ]] && existing+=("gemini")
  DETECTED_EXISTING_AI="${existing[*]}"
}

print_scan_results() {
  echo "=== Project Scan Results ==="
  echo "  Name:        $DETECTED_NAME"
  echo "  Language:    ${DETECTED_LANG:-unknown}"
  echo "  Framework:   ${DETECTED_FRAMEWORK:-none}"
  echo "  Pkg Manager: ${DETECTED_PKG_MANAGER:-none}"
  echo "  Tests:       ${DETECTED_TEST_FRAMEWORK:-none}"
  echo "  CI:          ${DETECTED_CI:-none}"
  echo "  Database:    ${DETECTED_DB:-none}"
  echo "  Existing AI: ${DETECTED_EXISTING_AI:-none}"
  echo ""
  echo "  Commands:"
  echo "    Build:     ${DETECTED_BUILD_CMD:-N/A}"
  echo "    Test:      ${DETECTED_TEST_CMD:-N/A}"
  echo "    Lint:      ${DETECTED_LINT_CMD:-N/A}"
  echo "    Typecheck: ${DETECTED_TYPECHECK_CMD:-N/A}"
  echo "==========================="
}

recommend_tier() {
  local tier="L2"
  # If project has CI + many deps → L3
  if [[ -n "$DETECTED_CI" ]] && [[ -f "${1:-.}/package.json" ]]; then
    local dep_count
    dep_count=$(grep -c '"' "${1:-.}/package.json" 2>/dev/null || echo 0)
    if [[ "$dep_count" -gt 100 ]]; then
      tier="L3"
    fi
  fi
  echo "$tier"
}
