# pstack (no-comments skill and comment-sicko agent)

Vendored unmodified from https://github.com/backnotprop/pstack (MIT, copyright Lauren Tan; see `LICENSE`).

- `claude/skills/no-comments/SKILL.md` and `claude/skills/no-comments/references/comment-sicko.md`
- `claude/agents/comment-sicko.md`

`/no-comments` is a manual cleanup command (the skill sets `disable-model-invocation`): it spawns the comment-sicko subagent to delete low-value comments from the current diff. It optionally calls other pstack skills (`poteto-mode`, `architect`, `why`, `principle-*`) that are not vendored here; it still works without them.
