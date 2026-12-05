# 0001. Record lasting decisions as ADRs

## Context

AI sessions forget what happened. So do busy teammates. A living plan is enough for short-lived choices during a piece of work. Some choices should last.

## Decision

Keep everyday choices in the Decision log of the relevant file under `docs/plans/`. When a choice should last, add a numbered file in `docs/adr/`.

## Rejected

- One shared `DECISIONS.md` or `PROGRESS.md` for the whole repository, because it is a merge-conflict and staleness risk.
- Keeping decisions only in chat, auto memory, or a home folder.

## Revisit if

The team stops updating the plans, or the ADR folder becomes a junk drawer.
