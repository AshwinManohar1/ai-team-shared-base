#!/usr/bin/env bash
# Fail if files named in AGENTS.md or in skill docs are missing.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

fail=0
required=(
  AGENTS.md
  CLAUDE.md
  GEMINI.md
  scripts/check.sh
  scripts/review.sh
  scripts/agent-guard.sh
  scripts/install-lefthook.sh
  docs/plans/TEMPLATE.md
  docs/plans/README.md
  docs/adr/0001-record-decisions.md
  docs/onboarding.md
  .agents/skills/review/SKILL.md
  .agents/skills/onboard/SKILL.md
  .claude/skills
  .cursor/hooks.json
  .cursor/rules/agents.mdc
  lefthook.yml
  .github/workflows/check.yml
  .github/CODEOWNERS
)

for f in "${required[@]}"; do
  if [[ ! -e "$f" ]]; then
    echo "missing required file: $f" >&2
    fail=1
  fi
done

# Extract backtick file-like paths from AGENTS.md and skill files, and
# warn (then fail) if a clearly-repo-relative existing-pattern path is missing.
# Conservative: only check paths that start with docs/, scripts/, .agents/, .claude/, .gemini/, or .github/.
mapfile -t mentioned < <(
  grep -RhoE '`((docs|scripts|\.agents|\.claude|\.gemini|\.github)/[^` ]+)`' \
    AGENTS.md .agents/skills/*/SKILL.md docs/*.md 2>/dev/null \
    | sed 's/`//g' \
    | sort -u || true
)

for f in "${mentioned[@]:-}"; do
  [[ -z "$f" ]] && continue
  # skip globs and placeholders
  if [[ "$f" == *['*<>']* ]]; then
    continue
  fi
  if [[ ! -e "$f" ]]; then
    echo "named in docs but missing: $f" >&2
    fail=1
  fi
done

if [[ "$fail" -ne 0 ]]; then
  exit 1
fi

echo "agent docs check passed"
