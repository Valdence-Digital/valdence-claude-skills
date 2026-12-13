# valdence-claude-skills

Claude Code skills shared by every project of the machine, installed as `~/.claude/skills`.

Ten skills forked from the [superpowers](https://github.com/obra/superpowers) plugin 7.0.2 (MIT, a `LICENSE` in each
folder; the plugin is no longer installed):

- `subagent-driven-development` — execute a plan with one subagent per task, a review after each, a ledger, under
  five context-budget rules; every change from upstream and the merge procedure are in its `UPSTREAM.md`
- `brainstorming` (writes the spec to `docs/superpowers/specs/`), `writing-plans` (`docs/superpowers/plans/`),
  `executing-plans` (inline execution; its scripts call `subagent-driven-development/scripts`)
- `test-driven-development`, `systematic-debugging`, `verification-before-completion`, `using-git-worktrees`,
  `requesting-code-review`, `finishing-a-development-branch`

`synced/` (managed by claude.ai) and `.trash/` are not versioned.
