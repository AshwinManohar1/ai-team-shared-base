---
name: release-notes
description: Write release notes for a tagged version using the team template. Use when asked for release notes or a changelog entry.
---

1. Run `.agents/skills/release-notes/scripts/collect-changes.sh <previous-tag> <new-tag>`.
2. Group changes into Added, Changed, and Fixed, using `template.md`.
3. Link every item to a pull request or commit. Never invent an item that has no commit.
