#!/usr/bin/env bash
# Review hook. Used by Lefthook pre-push and by the Claude Code PreToolUse hook.
#
# When stdin is a Claude hook payload for a command other than git commit or
# git push, exit 0 at once. Git's pre-push stdin is plain text, not JSON, so
# a failed jq parse must not abort the hook.
#
# Exit 2 when the review ends with BLOCK. That blocks the Claude tool call.
# If no agent CLI is installed, run scripts/check.sh and continue, unless
# FAIL_IF_NO_AGENT=1.
#
# --self-test stops after the stdin decision and prints a marker. The team
# check uses it so this script does not call check.sh again.
set -euo pipefail

if [[ "${TEAM_REVIEW_CHILD:-}" == "1" ]]; then
  exit 0
fi

self_test=0
if [[ "${1:-}" == "--self-test" ]]; then
  self_test=1
fi

FAIL_IF_NO_AGENT="${FAIL_IF_NO_AGENT:-0}"
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

if [[ ! -t 0 ]]; then
  payload="$(cat || true)"
  if [[ -n "${payload:-}" ]] && command -v jq >/dev/null 2>&1; then
    event="$(printf '%s' "$payload" | jq -r '.hook_event_name // empty' 2>/dev/null || true)"
    if [[ -n "$event" ]]; then
      cmd="$(printf '%s' "$payload" | jq -r '.tool_input.command // empty' 2>/dev/null || true)"
      if ! printf '%s\n' "$cmd" | grep -Eq '(^|[[:space:];&|(])git[[:space:]]+(commit|push)([[:space:]]|$)'; then
        exit 0
      fi
    fi
  fi
fi

if [[ "$self_test" -eq 1 ]]; then
  echo "review.sh: self-test"
  exit 0
fi

skill="$root/.agents/skills/review/SKILL.md"
if [[ ! -f "$skill" ]]; then
  echo "review.sh: missing $skill" >&2
  exit 1
fi

diff_text="$(
  {
    echo "## git status"
    git status --short || true
    echo
    echo "## staged diff"
    git diff --cached -- . || true
    echo
    echo "## unstaged diff"
    git diff -- . || true
    echo
    echo "## recent commits"
    git log --oneline -15 || true
    echo
    echo "## unpushed commits"
    if git rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' >/dev/null 2>&1; then
      git log --oneline '@{upstream}..HEAD' || true
      echo
      git diff --stat '@{upstream}...HEAD' || true
    else
      echo "(no upstream)"
    fi
  } 2>/dev/null || true
)"
diff_text="${diff_text:0:60000}"

prompt="Follow ${skill}. Review the git changes below. The diff is included, so do not change files. Report only concrete problems. The last line of your answer must be exactly BLOCK or exactly OK.

${diff_text}"

is_block() {
  local out="$1"
  local last
  last="$(printf '%s\n' "$out" | awk 'NF { line = $0 } END { print line }')"
  last="$(printf '%s' "$last" | tr -d '*_`' | awk '{$1=$1; print}')"
  [[ "$last" == "BLOCK" ]]
}

run_review() {
  local out msgfile
  if command -v claude >/dev/null 2>&1; then
    # dontAsk refuses tool calls that are not already allowed. The diff is in
    # the prompt, so the review does not need tools. Disable hooks so this
    # call does not start another review.
    out="$(TEAM_REVIEW_CHILD=1 claude -p "$prompt" --permission-mode dontAsk --settings '{"disableAllHooks":true}' 2>&1)" || true
    printf '%s\n' "$out"
    if is_block "$out"; then
      return 2
    fi
    return 0
  fi
  if command -v codex >/dev/null 2>&1; then
    msgfile="$(mktemp)"
    out="$(TEAM_REVIEW_CHILD=1 codex exec --sandbox read-only --ask-for-approval never --color never --trust --output-last-message "$msgfile" "$prompt" 2>&1)" || true
    if [[ -s "$msgfile" ]]; then
      out="$(cat "$msgfile")"
    fi
    rm -f "$msgfile"
    printf '%s\n' "$out"
    if is_block "$out"; then
      return 2
    fi
    return 0
  fi
  return 3
}

set +e
run_review
rc=$?
set -e

if [[ "$rc" -eq 2 ]]; then
  echo "review.sh: blocking issue found" >&2
  exit 2
fi
if [[ "$rc" -eq 0 ]]; then
  echo "review.sh: review finished"
  exit 0
fi

echo "review.sh: no agent CLI found (claude or codex)." >&2
echo "Falling back to scripts/check.sh only." >&2
if ! bash "$root/scripts/check.sh"; then
  exit 1
fi
if [[ "$FAIL_IF_NO_AGENT" == "1" ]]; then
  echo "review.sh: FAIL_IF_NO_AGENT=1, refusing to continue without a review" >&2
  exit 1
fi
exit 0
