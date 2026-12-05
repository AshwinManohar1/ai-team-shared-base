# Initial shared base

## Purpose

A teammate, or a coding agent, can clone this repository, run `scripts/check.sh`, and follow the same rules, skills, plans, and hooks.

## Progress

- [x] Add shared rules, skills, hooks, CI, and a plan template
- [x] Confirm `scripts/check.sh` passes on a clean copy
- [ ] Replace placeholder app commands when this base is copied into a real app

## Decision log

- 2026-12-06 — Keep a living plan per task under `docs/plans/`, not one shared `PROGRESS.md` for the whole repo. A single log file is a merge-conflict and staleness risk. Promote a lasting choice to `docs/adr/`.
- 2026-12-06 — Do not commit raw session transcripts by default.
- 2026-12-05 — Claude Code and Cursor measure hook timeouts in seconds. Gemini CLI measures them in milliseconds. Cursor permission hooks must print JSON on success. Lefthook's Linux download name includes the version.

## Left open

- Choose a license if the repo should be reused outside the team
