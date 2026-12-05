# Add this base to an existing repo

1. Ask each person which prompts, rules, and commands they actually reuse.
2. Write `AGENTS.md` from what CI and the linters already enforce. Point `CLAUDE.md` and Gemini settings at it.
3. Add `docs/plans/` and the plan template. Start a plan with the next piece of work. Do not backfill history.
4. Promote the two or three most used personal workflows into `.agents/skills/`, one pull request each.
5. Add `scripts/check.sh` so it wraps your existing lint and tests. Point Lefthook and CI at it.
6. Add `scripts/review.sh` and the review hook once the basic checks are stable.
7. Add a rule only when a mistake happens twice.
