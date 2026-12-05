# Plans

Keep a living plan for each non-trivial piece of work. Do not keep one shared progress file for the whole repository.

This follows a pattern used by several tools: a per-task plan or spec in the repo (Codex ExecPlans, Cursor plans saved to the workspace, Kiro feature specs, GitHub Spec Kit, Cline's project markdown). Personal tool memory (Claude auto memory, Devin Memory, plans left in a home folder) does not exist for the team.

## How to use

1. Copy `TEMPLATE.md` to a new file named `YYYY-MM-DD-short-title.md`.
2. At the start of a session, read the plan for this work, plus recent `git log`.
3. Do the work. Update the Progress list and the Decision log as you go.
4. If a choice should last beyond this task, promote it to `docs/adr/` with a pull request.
5. Commit the plan with the code. It can stay with the pull request.

Do not commit raw session transcripts by default. They can contain secrets, and they are hard to review. If the team wants them, keep them in a path the team has agreed, and treat them as evidence, not as the source of truth.
