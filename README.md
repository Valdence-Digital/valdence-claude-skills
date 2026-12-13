# valdence-claude-skills

Claude Code skills and agents shared by every project of the machine: the method skills (plan, execute, review,
debug), the build skills of Next.js projects — showcase sites, SaaS, admin areas — and of C# / ASP.NET Core back
ends, and the agents that implement the frontend (Next.js) and backend (C#) parts of a task. A skill or an agent here holds the method only;
what is proper to one project (its paths, helpers, guards, commands) stays in that project, in an **addendum** the
skill reads first.

- [Install](#install)
- [Project addenda](#project-addenda)
- [The skills](#the-skills)
- [The agents](#the-agents)
- [Adding or changing a skill](#adding-or-changing-a-skill)
- [License](#license)

## Install

```bash
git clone git@github.com:Valdence-Digital/valdence-claude-skills.git
cd valdence-claude-skills
./setup
```

`./setup` links each folder of `skills/` into `~/.claude/skills/` and each agent file of `agents/` into
`~/.claude/agents/`, where Claude Code reads user skills and agents. On Windows, run it from Git Bash: a skill becomes a
junction (no administrator right, no developer mode); an agent becomes a symbolic link, which needs the developer
mode — without it the file is copied, and `./setup` is run again after a pull that changed it. Elsewhere both are
symbolic links.

A `git pull` then updates every project at once; run `./setup` again only when a skill or an agent is added or
removed. A session already open keeps the list of skills it started with: open a new one.

| Option | Effect |
|---|---|
| `--copy` | copy instead of linking (a machine where links are refused; a `git pull` no longer reaches the copies) |
| `--force` | also replace a real folder or file of the same name (a skill folder is moved to `~/.claude/skills/.trash/`) |
| `--uninstall` | remove the links that point into this repository, and nothing else |
| `--target DIR` | install the skills into `DIR` (or set `CLAUDE_SKILLS_DIR`) |
| `--agents DIR` | install the agents into `DIR` (or set `CLAUDE_AGENTS_DIR`) |
| `--dry-run` | print what would be done |

Anything else under `~/.claude/skills/` and `~/.claude/agents/` (`synced/`, managed by claude.ai, a skill of another
source) is left alone. A project's own skill or agent (in its `.claude/`) never takes the name of a global one: the
two would compete, and the project's rules go in an addendum instead.

## Project addenda

A shared skill must not name one project's files, or it cannot be shared. Each build skill and agent therefore begins
with the same step:

> Read `.claude/skill-addenda/<name>.md` at the root of the project if it exists: it names the project's paths,
> helpers, guards and tests, and wins over this skill wherever the two differ. Without one, take them from the
> project's `CLAUDE.md`. Where neither says, follow this skill.

So a project adapts a skill without copying it:

```
my-project/
  CLAUDE.md                       ← read at every session: the project's map and its rules
  .claude/
    skill-addenda/
      new-page.md                 ← read only when new-page runs
      db-schema.md
      frontend-dev.md             ← read by the frontend-dev agent
    skills/                       ← the project's own skills, if any (a different name from every global one)
```

**Why an addendum and not a second skill or the `CLAUDE.md`.** One skill triggers, so the project's rules are never
skipped because the wrong one fired; nothing collides by name; and the rules are read only when the task needs them,
where `CLAUDE.md` is read at every session.

**Writing one.** Plain Markdown, no frontmatter. Start with a line that says which global skill it completes, then
write only what is proper to the project:

```markdown
# Addendum My Project — new-page

Completes the global skill `new-page`: this file names My Project's paths and rules, and wins over the global text
wherever the two differ.

## Routes

The route table is `src/data/routes.ts`: one camelCase key per page, the value is the path. ...

## Protected pages

Under `app/(site)/dashboard/`, covered by the proxy's matcher `['/dashboard/:path*']`. ...

## Checks

`pnpm tsc --noEmit && pnpm lint`
```

A project without an addendum still gets the skill; the skill then takes what it needs from `CLAUDE.md`. A rule that
holds for every project belongs in the skill, not in an addendum.

## The skills

### Build skills (Next.js / React / TypeScript)

Written for Next.js App Router, React 19, TypeScript, Tailwind CSS 4, Zod, Vitest and pnpm. An addendum names the
rest (next-intl, Better Auth, Prisma, a separate back end).

| Skill | Use it when | Covers |
|---|---|---|
| `new-page` | adding a page or a route | public, protected or API route; the route table; tab title, SEO description, canonical; the `not-found.tsx` of a detail page; translations; a form's Server Action; checks |
| `new-component` | creating a standalone component | where it goes; props interface; export and JSDoc; client or server; classes, icons, overlays; accessibility |
| `new-validation` | adding a Zod schema | where schemas live; error messages as translation keys; reusing shared rules; the inferred type; one schema on both sides |
| `new-chart` | creating a Recharts chart | reuse before a new file; `ResponsiveContainer`; theme colours in light and dark; numbers; chart types; testing under jsdom |
| `email-template` | adding a transactional e-mail | template name; HTML with inline styles; plain text from the same data; translated content; send errors; a test reading the real mail |
| `db-schema` | changing a Prisma schema or running Prisma | guarded `migrate dev` / `reset`; `migrate diff` when another tool shares the database; reading the SQL first; Better Auth's tables |
| `review-checklist` | reviewing before a merge | what ESLint misses: types, JSDoc, routes, server-side checks, honeypot, accessibility, translations, secrets, tokens, tests; then `requesting-code-review` |

`review-checklist` is not named `code-review`: Claude Code has its own `/code-review`, which a skill of the same name
would hide.

### Build skills (C# / ASP.NET Core back end)

Written for a C# / ASP.NET Core API built as vertical slices under Clean Architecture rules (a Mediator request and
handler per use case, FluentValidation, EF Core behind repositories, xUnit, Testcontainers). An addendum names the
project's paths, its Mediator library and its checks.

| Skill | Use it when | Covers |
|---|---|---|
| `csharp-endpoint` | adding or changing an endpoint | the slice folder; the request with the caller's id; shape validation; the handler and its outcome; business codes as problem details; the repository; the route; unit, integration and route tests |
| `nextjs-csharp-feature` | a full-stack feature, Next.js front end on a C# back end | the contract first; the backend slice (`csharp-endpoint`); the Server Action and its server-side backend client; the component; translations; checks of both sides; `csharp-backend-dev` then `frontend-dev` |

### Method skills (any project)

Ten skills forked from the [superpowers](https://github.com/obra/superpowers) plugin 7.0.2 (MIT, a `LICENSE` in each
folder; the plugin is no longer installed):

- `subagent-driven-development` — execute a plan with one subagent per task, a review after each, a ledger, under
  five context-budget rules; every change from upstream and the merge procedure are in its `UPSTREAM.md`
- `brainstorming` (writes the spec to `docs/superpowers/specs/`), `writing-plans` (`docs/superpowers/plans/`),
  `executing-plans` (inline execution; its scripts call `subagent-driven-development/scripts`, so both are installed
  together)
- `test-driven-development`, `systematic-debugging`, `verification-before-completion`, `using-git-worktrees`,
  `requesting-code-review`, `finishing-a-development-branch`

They call their scripts by their installed path, `~/.claude/skills/<skill>/scripts/…`.

## The agents

| Agent | Role | Addendum |
|---|---|---|
| `frontend-dev` | implements the frontend part of a task in a Next.js / React project (pages, components, Server Actions, forms, translations, tests) | `.claude/skill-addenda/frontend-dev.md` |
| `csharp-backend-dev` | implements the backend part of a task in a C# / ASP.NET Core project built as vertical slices under Clean Architecture rules (endpoints, Mediator handlers, validation, domain, EF Core, migrations), with its unit and integration tests | `.claude/skill-addenda/csharp-backend-dev.md` |

Both are dispatched by `subagent-driven-development` or a project skill and hand back around 100 tool calls.
[`agents/README.md`](agents/README.md) describes what each applies, the tests the backend agent delivers, an
addendum to start from and how to dispatch them.

## Adding or changing a skill

- Edit the skill **here**, in the repository: with links, `~/.claude/skills/` shows the same files. Commit and push;
  on another machine, `git pull`.
- A new skill is a folder `skills/<name>/` with its `SKILL.md` (frontmatter `name` and `description`: the
  description says when to use it, since it is what makes Claude pick it). Run `./setup` to link it.
- Keep a `SKILL.md` under 20,000 characters (Claude Code re-attaches a skill cut there after a compaction): move the
  detail into files beside it that the skill names.
- A build skill names no project: it begins with the addendum step above, and its examples use generic names.
- Check a name against Claude Code's built-in commands and skills before adding it.
- Mobile skills (Expo / React Native) will be written with the first mobile project, once its stack is chosen.

## License

MIT, copyright (c) 2026 Valdence Digital: see `LICENSE`. The ten method skills are derived from
[superpowers](https://github.com/obra/superpowers) 7.0.2, copyright (c) 2025 Jesse Vincent, under the MIT License:
each of their folders keeps its original `LICENSE`, and `THIRD_PARTY_NOTICES.md` lists them with the original
notice. A copy or a fork of this repository keeps `LICENSE`, `THIRD_PARTY_NOTICES.md` and those `LICENSE` files.
