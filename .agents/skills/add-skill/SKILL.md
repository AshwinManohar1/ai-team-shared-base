---
name: add-skill
description: Help a teammate add a new project skill under .agents/skills/. Use when creating or reviewing a skill.
---

1. Use a short, unique name. Check existing folders in `.agents/skills/` first.
2. Create `.agents/skills/<name>/SKILL.md` with `name` and `description` frontmatter.
3. The description must say when to use the skill, in one or two sentences.
4. Keep steps concrete. Prefer a command over a vague instruction.
5. If the skill needs a script, put it in `.agents/skills/<name>/scripts/` and make it executable.
6. Tell the author to test the skill in a fresh session, then open a pull request.
