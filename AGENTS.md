# AGENTS.md

Team rules for every coding agent and every human contributor.

## Start of a session

1. Read this file.
2. Read any open plan in `docs/plans/` that relates to this work, or create one for non-trivial work. Also skim recent `docs/adr/` records.
3. Read recent `git log --oneline -20`.
4. If you are new to the repo, also read `docs/onboarding.md`.

## Commands

Use these commands. Do not invent replacements.

- Check everything: `scripts/check.sh`
- Check only staged files, when the scripts support it: `scripts/check.sh --staged`
- Review a change: `scripts/review.sh`
- Install Lefthook and git hooks: `scripts/install-lefthook.sh`
- Install git hooks when Lefthook is already installed: `lefthook install`

Replace the next line with the real project commands when you copy this base into an app repo:

- This template repo has no application build. `scripts/check.sh` is the check command.

## Boundaries

- Always: run `scripts/check.sh` before you say you are done.
- Always: for non-trivial work, open or create a plan in `docs/plans/`, and update its Progress and Decision log before you stop.
- Always: promote a choice that should last into `docs/adr/`.
- Ask first: new dependencies, schema changes, anything in `infra/`, changes to hooks or CI.
- Never: commit secrets, edit `.github/workflows/` without a code-owner review, skip hooks with `--no-verify` as a habit, or put API keys in `.mcp.json`.

## Review

Before a commit or pull request, the change should answer:

- How did we arrive at this?
- Did we read the related code, not only the diff?
- Is this consistent with the rest of the repo?
- Did we update the plan for this work?

Use the `/review` skill or `scripts/review.sh`.

## Skills

Project skills live in `.agents/skills/`. Add a new skill only with a pull request. See the `/add-skill` skill.
