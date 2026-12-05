---
name: review
description: Review a code change the way a teammate would. Use before commit, push, or a pull request. Load when asked to review, or when a review hook runs.
---

You are reviewing a change for this team. Do not praise the change. Do not invent problems.

## What to read

1. The diff (staged, unstaged, or the commits being pushed).
2. The related files around the change, not only the diff.
3. `AGENTS.md`, and any nearby `AGENTS.md` in the folders you touched.
4. The plan for this work in `docs/plans/`, if one exists.
5. Recent `git log` for the files you touched.

## Questions you must answer

- How did we arrive at this change? If the log does not say, flag it.
- Did we read the related code, not only the diff?
- Is this consistent with the rest of the repo (helpers, error handling, tests, naming)?
- Did we update the plan for this work, including a decision log entry if we chose X over Y?

## How to report

- List only concrete problems, each with a file path and a short reason.
- Separate blocking issues from optional suggestions.
- Conclude with `BLOCK` if there is a blocking issue, or `OK` if there is none.
- A missing test for a new behaviour is blocking. A missing or stale plan for a non-trivial change is blocking. Style nits are suggestions.

If this repo contains Cloudflare Workers code, also follow the Cloudflare `workers-code-review` or `workers-best-practices` skill if it is installed. See `docs/cloudflare-skills.md`.
