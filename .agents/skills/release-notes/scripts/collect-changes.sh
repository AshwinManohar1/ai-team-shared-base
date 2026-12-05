#!/usr/bin/env bash
set -euo pipefail
prev="${1:-}"
new="${2:-HEAD}"
if [[ -z "$prev" ]]; then
  echo "usage: collect-changes.sh <previous-tag> <new-tag>" >&2
  exit 1
fi
git log --oneline "${prev}..${new}"
