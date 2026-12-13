# valdence-claude-skills

Claude Code skills shared by every project of the machine. The repository lives anywhere (here `C:\Github`);
`./setup` links each folder of `skills/` into `~/.claude/skills/`, where Claude Code reads user skills.

## Install

```bash
git clone git@github.com:Valdence-Digital/valdence-claude-skills.git
cd valdence-claude-skills
./setup
```

On Windows, run it from Git Bash: each skill becomes a junction (no administrator right, no developer mode). Elsewhere
it is a symbolic link. A `git pull` then updates every project at once; run `./setup` again only when a skill is added
or removed. A session already open keeps the list of skills it started with: open a new one.

| Option | Effect |
|---|---|
| `--copy` | copy the folders instead of linking them (a machine where links are refused; a `git pull` no longer reaches them) |
| `--force` | also replace a real folder of the same name, moved to `~/.claude/skills/.trash/` |
| `--uninstall` | remove the links that point into this repository, and nothing else |
| `--target DIR` | install into `DIR` (or set `CLAUDE_SKILLS_DIR`) |
| `--dry-run` | print what would be done |

Anything else under `~/.claude/skills/` (`synced/`, managed by claude.ai, a skill of another source) is left alone.

## The skills

Ten skills forked from the [superpowers](https://github.com/obra/superpowers) plugin 7.0.2 (MIT, a `LICENSE` in each
folder; the plugin is no longer installed):

- `subagent-driven-development` — execute a plan with one subagent per task, a review after each, a ledger, under
  five context-budget rules; every change from upstream and the merge procedure are in its `UPSTREAM.md`
- `brainstorming` (writes the spec to `docs/superpowers/specs/`), `writing-plans` (`docs/superpowers/plans/`),
  `executing-plans` (inline execution; its scripts call `subagent-driven-development/scripts`, so both are installed
  together)
- `test-driven-development`, `systematic-debugging`, `verification-before-completion`, `using-git-worktrees`,
  `requesting-code-review`, `finishing-a-development-branch`

The skills call their scripts by their installed path, `~/.claude/skills/<skill>/scripts/…`. Edit a skill here, in
the repository: with links, `~/.claude/skills/` shows the same files.
