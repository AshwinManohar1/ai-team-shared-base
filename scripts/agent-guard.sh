#!/usr/bin/env bash
# Shared guard for Claude Code, Gemini CLI, and Cursor.
#
# Claude Code and Gemini CLI:
#   exit 0 allows the tool call. Exit 2 blocks it.
#   Write the reason to stderr. Do not print plain text on stdout.
#   Gemini treats non-JSON stdout as a failed hook and then allows the tool.
#
# Cursor permission hooks:
#   exit 0 must print JSON, for example {"permission":"allow"}.
#   Empty stdout is treated as a block. Exit 2 also blocks.
#   A Cursor payload has cursor_version, or a hook_event_name that starts
#   with a lowercase letter (beforeShellExecution, preToolUse, beforeReadFile).
#   Claude's hook_event_name is PreToolUse.
#
# Claude Code and Cursor timeouts are in seconds. Gemini CLI timeouts are
# in milliseconds. Those values live in the settings files, not here.
set -euo pipefail

if ! command -v jq >/dev/null 2>&1; then
  echo "agent-guard: jq is required" >&2
  exit 2
fi

payload="$(cat || true)"
if [[ -z "${payload}" ]]; then
  exit 0
fi

if ! printf '%s' "$payload" | jq -e 'type == "object"' >/dev/null 2>&1; then
  echo "agent-guard: hook input is not a JSON object" >&2
  exit 2
fi

is_cursor=0
if printf '%s' "$payload" | jq -e '(.cursor_version != null) or (.hook_event_name | type == "string" and test("^[a-z]"))' >/dev/null 2>&1; then
  is_cursor=1
fi

allow() {
  if [[ "$is_cursor" -eq 1 ]]; then
    printf '%s\n' '{"permission":"allow"}'
  fi
  exit 0
}

deny() {
  local msg="$1"
  if [[ "$is_cursor" -eq 1 ]]; then
    jq -nc --arg m "$msg" '{permission:"deny", user_message:$m, agent_message:$m}'
    exit 0
  fi
  printf '%s\n' "$msg" >&2
  exit 2
}

cmd="$(printf '%s' "$payload" | jq -r '.tool_input.command // .tool_input.command_line // .command // empty')"
path="$(printf '%s' "$payload" | jq -r '.tool_input.file_path // .tool_input.path // .file_path // .path // empty')"

# --force also matches --force-with-lease.
# rm -rf of an absolute path is blocked. rm -rf of a relative path is not.
block_cmd_regex='(curl[[:space:]].*\|[[:space:]]*(bash|sh|zsh)|rm[[:space:]]+-[rf]{1,2}[[:space:]]+/|git[[:space:]]+push[[:space:]]+[^;]*--force|git[[:space:]]+push[[:space:]]+[^;]*-f([[:space:]]|$)|--no-verify|git[[:space:]]+reset[[:space:]]+--hard)'
block_path_regex='(^|/)\.env($|\.)|(^|/)secrets/|(^|/)\.git/config$'

if [[ -n "$cmd" ]] && printf '%s\n' "$cmd" | grep -Eq "$block_cmd_regex"; then
  deny "blocked by team hook: this command is not allowed"
fi

if [[ -n "$path" ]] && printf '%s\n' "$path" | grep -Eq "$block_path_regex"; then
  deny "blocked by team hook: this path is not allowed"
fi

allow
