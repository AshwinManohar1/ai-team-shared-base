# Cloudflare agent skills

Add these only if this repository contains Cloudflare Workers or other Cloudflare Developer Platform code.

Official collection: https://github.com/cloudflare/skills

Install options, from that repository's README:

- Codex: `codex plugin marketplace add cloudflare/skills` then `codex plugin add cloudflare@cloudflare`
- Claude Code: `/plugin marketplace add cloudflare/skills` then `/plugin install cloudflare@cloudflare`
- Cursor: install from the Cursor Marketplace, or use Settings, Rules, Add Rule, Remote Rule (Github), and enter `cloudflare/skills`
- VS Code / GitHub Copilot: Command Palette, "Chat: Install Plugin From Source", then `https://github.com/cloudflare/skills`
- Any Agent Skills client: `npx skills add https://github.com/cloudflare/skills`
- GitHub CLI: `gh skill install cloudflare/skills`

`workers-best-practices` is for writing, reviewing, or configuring production Workers.

A more focused review skill, named workers-code-review, lives in the cloudflare-docs GitHub repository on the `production` branch: https://github.com/cloudflare/cloudflare-docs/tree/production/.agents/skills/workers-code-review. It tells the agent to read full files, not only the diff, and to run the real type-check and lint commands. It is for Workers and Cloudflare Developer Platform code, not for every stack.

Cloudflare's April 2026 blog post, "Orchestrating AI Code Review at scale" (https://blog.cloudflare.com/ai-code-review/), describes an internal CI review system. That system is not installed from the public skills repo. Do not claim otherwise.

The team `/review` skill in this repo stays the default for general changes.
