# ai-team-shared-base

A shared base for a team that uses AI coding agents (Claude Code, Gemini CLI, Codex, Cursor, and GitHub Copilot) and for teammates who write code by hand.

The problem is simple. The code can compile and the tests can pass, and a reviewer still cannot see how the change was made. If the rules, skills, and decisions live in one person's chat, the review is a guess.

This repo is the companion to [Team Collaboration With AI Coding Agents: Same Rules, Same Skills, Same Hooks for Everyone](https://medium.com/@ashwindevelops/team-collaboration-with-ai-coding-agents-same-rules-same-skills-same-hooks-for-everyone-ba8dfa3d7cdd). [Also on Substack](https://ashwinmanohar.substack.com/p/team-collaboration-with-ai-coding).

Repo: https://github.com/AshwinManohar1/ai-team-shared-base

## The Home-Directory Rule

If it lives in `~/`, it does not exist for the team.

Personal tool settings can stay in your home folder. Team rules, skills, hooks, plans, and decisions belong in this repo.

```text
Personal (only you)          Team (everyone who clones)
~/.claude/                   .claude/
~/.gemini/                   .gemini/
~/.agents/skills/            .agents/skills/
A note in a private chat     docs/plans/
```

## Five layers

1. **Tell** — one `AGENTS.md` that every agent reads, plus a thin pointer for each tool.
2. **Teach** — shared skills in `.agents/skills/`. One person adds a skill. Everyone can use it.
3. **Log** — a living plan per task in `docs/plans/`, plus `docs/adr/` for decisions that should last.
4. **Guard** — hooks that block risky commands, and a review before commit or push.
5. **Gate** — git hooks, CI, and CODEOWNERS. These run even if nobody uses an AI.

## Tell

`AGENTS.md` is the only copy of the team rules. Keep it short. Put commands first.

| Tool | How it finds the rules |
| --- | --- |
| Codex | Reads `AGENTS.md`. Do not add `AGENTS.override.md`. Codex would read that file instead. |
| Cursor | Reads `AGENTS.md`. `.cursor/rules/agents.mdc` is a pointer, not a second copy. |
| Claude Code | `CLAUDE.md` contains `@AGENTS.md`. If a `CLAUDE.md` exists and does not import `AGENTS.md`, Claude does not load `AGENTS.md`. |
| Gemini CLI | `.gemini/settings.json` sets `context.fileName` to `AGENTS.md` and `GEMINI.md`. `GEMINI.md` is only for Gemini-specific notes. |
| GitHub Copilot | Reads `AGENTS.md`. `.github/copilot-instructions.md` points at that file. |

## Teach

Project skills live in `.agents/skills/`. Each skill is a folder with a `SKILL.md` file. The agent sees the name and description first, and loads the steps only when the task matches.

Codex, Gemini CLI, Cursor, and GitHub Copilot read `.agents/skills/`. Claude Code reads `.claude/skills/`, so this repo links that folder:

```bash
ln -s ../.agents/skills .claude/skills
```

The link is committed. Test it in your Claude Code version. On Windows, turn on git symlinks, or copy the skills folder and change the symlink check in `scripts/check.sh`.

The same idea covers the rest of the toolkit. `.claude/agents/reviewer.md` is a small helper the team can change together. `.mcp.json` is the shared tool-connection file. Leave it empty until you add a server, and never put a password or API key in it.

To add a skill, follow `.agents/skills/add-skill/`, then open a pull request. A code owner of `.agents/` must review it.

## Log

Do not keep one shared progress file for the whole repository. That file becomes a merge conflict, and it goes stale.

For each non-trivial piece of work, add a living plan under `docs/plans/`, using `docs/plans/TEMPLATE.md`. At the start of a session, read that plan and recent `git log`. At the end, update the Progress list and the Decision log. Promote a decision to `docs/adr/` only when it should last. Do not rewrite an accepted ADR. Add a new record if the decision changes.

This follows a widely used pattern: a per-task plan in the repo (a progress file plus git history, Codex ExecPlans, Cursor plans saved to the workspace, Kiro feature specs, GitHub Spec Kit, Cline's project markdown). Personal tool memory, and plans left in a home folder, do not exist for the team.

See [docs/plans/README.md](docs/plans/README.md).

A new teammate can read [docs/onboarding.md](docs/onboarding.md), the open plans, the ADRs, and [docs/runbooks/deploy.md](docs/runbooks/deploy.md). The `/onboard` skill walks through those files and runs `scripts/check.sh`. A person who does not use an agent can read the same files.

## Guard

`scripts/agent-guard.sh` blocks a few risky commands and secret paths. It is wired here:

- Claude Code `PreToolUse` in `.claude/settings.json`. Exit code 2 blocks the tool call. A hook that crashes or times out also blocks, because `onFailure` is `block`. Timeouts are in seconds.
- Gemini CLI `BeforeTool` in `.gemini/settings.json`. Exit code 2 blocks the tool call. The script must not print plain text on stdout. Timeouts are in milliseconds. `hooksConfig.enabled` is set, because that is the current switch.
- Cursor `beforeShellExecution`, `beforeReadFile`, and `preToolUse` in `.cursor/hooks.json`. Cursor needs JSON on stdout, such as `{"permission":"allow"}`. Timeouts are in seconds. `failClosed` is set.

Claude also denies reads and edits of `.env` and `secrets/` in `.claude/settings.json`.

The review hook asks the same questions a human reviewer asks: how did we arrive at this, did we read the related code, is this consistent with the rest of the repo, and did we update the plan?

- Lefthook runs `scripts/check.sh --staged` on `pre-commit` and `scripts/review.sh` on `pre-push`.
- Claude Code also runs `scripts/review.sh` before a Bash tool call. The script returns at once unless the command is `git commit` or `git push`. Exit code 2 blocks the commit or push when the review's last line is `BLOCK`.
- `scripts/review.sh` calls `claude -p` or `codex exec` when one of those CLIs is installed. The nested Claude call turns hooks off so it does not review itself. If neither CLI is installed, the script falls back to `scripts/check.sh`. Set `FAIL_IF_NO_AGENT=1` if the team wants that case to fail.

Git hooks can be skipped with `--no-verify`. The agent guard blocks that flag. A person can still skip a hook. CI is the real gate. A human still reviews the pull request.

## Gate

- **Git hooks** give fast feedback. They are not the contract, because they can be skipped.
- **CI is the contract.** `.github/workflows/check.yml` runs the same `scripts/check.sh` on every pull request and on `main`.
- **CODEOWNERS** names who must review the toolkit. The maintainers own `AGENTS.md`, `.agents/`, `.claude/`, `.cursor/`, `.gemini/`, `.mcp.json`, `docs/plans/`, `docs/adr/`, `scripts/`, and `.github/`.

`AGENTS.md` names `scripts/check.sh`. The agent can run it. The git hook runs it. CI runs it. One command, several callers.

In GitHub, add a ruleset or branch protection on `main` that requires the `check` workflow and a review from code owners.

## Quick start (new repo)

1. Use this repository as a template, or copy the files into a new repo.
2. Keep the skills symlink: `.claude/skills` → `../.agents/skills`. On Windows, turn on git symlinks, or copy the folder and update the check.
3. Run `scripts/install-lefthook.sh`, or install [Lefthook](https://lefthook.dev/) yourself and run `lefthook install`. The dev container in `.devcontainer/` runs the install script on first start.
4. Run `scripts/check.sh`. It should pass on a clean copy of this template.
5. Open `AGENTS.md` and replace the placeholder commands with your real build and test commands when you copy this base into an app repo.
6. Edit `.github/CODEOWNERS` with your maintainer usernames.

Repos created from a GitHub template do not update later on their own. Keep skills you want to improve in a toolkit repo or a plugin when more than one repo needs them.

## Existing repo (brownfield)

See [docs/brownfield.md](docs/brownfield.md). Start from the checks you already have. Add a plan for the next piece of work. Add skills one pull request at a time. Add a rule only when a mistake happens twice.

## Cloudflare review skills

Cloudflare publishes official agent skills at https://github.com/cloudflare/skills. They are mainly for the Cloudflare Developer Platform. See [docs/cloudflare-skills.md](docs/cloudflare-skills.md) for the install commands. Do not copy those skills into this repo. Do not add them unless this repo actually contains Workers or other Cloudflare code. Keep the team `/review` skill for general changes.

## Where a shared base breaks

Skill lists get messy if you add too many. A stale plan is worse than none, so keep entries short, and let CI check that named scripts still exist. Do not add two skills with the same name. Skills, hooks, and MCP servers run code on a teammate's machine. Keep the approval steps those tools already show. Review these files like code.

## License

This project is [MIT licensed](LICENSE).
