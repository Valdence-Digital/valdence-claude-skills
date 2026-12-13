# Upstream of `subagent-driven-development`

## Base

- Plugin `superpowers` **7.0.2** (2026-11-03; MIT, `LICENSE` beside this file, unchanged since 7.0.0), skill
  `subagent-driven-development`, from <https://github.com/obra/superpowers>, tag `v7.0.2`, commit
  `22f0b463e7a5e579904dd6211a520321035526f7`.
- History: first copied from 7.0.0 (commit `bb92a77741419a4ab5f06e711a283343f1ada0c3`, from the plugin cache);
  merged up to 7.0.2 on 2026-12-13 from a clone of the repository (§ « Merging a future plugin version »). The
  plugin is no longer installed: this skill stands alone, and the sibling skills it names are the copies beside it
  under `~/.claude/skills/`. Until 2026-12-13 it lived in the Valinsight repository as `valinsight-sdd` (its git
  history holds items 1-38); it is now global under its upstream name (item 39), kept in the repository
  `valdence-claude-skills` (`skills/subagent-driven-development/`) and linked into `~/.claude/skills/` by its
  `./setup` (item 40).

Everything not listed below is byte-identical to 7.0.2: `scripts/sdd-repo`, `scripts/sdd-workspace` and
`scripts/review-package` included (`scripts/task-brief` differs by item 37). The scripts act on the repository of
the current directory, take `-C DIR` first, exit 2 outside a repository, and call each other through their own
directory, so they work unchanged from `~/.claude/skills/subagent-driven-development/scripts/` — and from
`~/.claude/skills/executing-plans/scripts/task-start` and `task-done`, which call `sdd-repo`, `sdd-workspace` and
`task-brief` here with 7.0.2's arguments.

The rules come from `CLAUDE.md` § « Sub-agents and context budget » (owner's decision, 2026-10-11):
**rule 1** — a fix round is a fresh agent, from the first round, a re-review too, and `SendMessage` is kept for
three cases; **rule 2** — an implementer hands back around 100 tool calls; **rule 3** — the controller works in a
new session every two or three tasks. Items below tagged **gap-fill (not stated by CLAUDE.md)** are the
adaptation's own: a point the rules leave open and this skill had to settle, or a mechanism the rules presuppose
without saying who provides it. Untagged items apply `CLAUDE.md` or only repair paths and contradictions.

**Where the text lives since 7.0.1.** Upstream 7.0.1 moved the fix loop, the final review and finish, the reports
that are not DONE, resuming, the pre-flight scan, batching and the « cannot verify » items into `references/*.md`,
each read from disk at the step that names it, because Claude Code re-attaches a skill cut at 20,000 characters
after a compaction (one session lost the five-round cap and ran 18 fix rounds). The items below name the file each
change now lives in; item 35 lists what the fork moved out of `SKILL.md` beyond upstream.

**Numbering.** An item keeps its number for good: nothing is renumbered, and a number is never reused. A new item
takes the next free number (the 7.0.2 merge starts at 33). An item that an upstream change made moot stays as one
line saying so. Items 24 to 26 exist twice for historical reasons, in § « Gap-fills of rule 1 » and in
§ « Owner's decisions of 2026-10-17 »; a reference to one of them names its section.

## Changes

### Identity

1. `SKILL.md`, frontmatter and title — `name: subagent-driven-development`, a description saying when to use it and that it is
   the repository's adaptation; title « Subagent-Driven Development (Valinsight) »; one paragraph under it naming
   the base (7.0.2), the licence, what changes, and this file.

### Rule 1 — fresh agent per fix round and per re-review

2. `SKILL.md`, § The Task Loop — paragraph « Fresh agents, not resumed ones » before § 1: the rule, a one-line
   reason and the three cases `SendMessage` is kept for. Its measured reason (launching ~1 % of the spend, the
   context re-read at every tool call the rest; resumed rounds 48 % of the sub-agents' cost, eight compacted; a
   five-minute cache, so a resume after a review rewrites the whole context) is in `references/fresh-agents.md`
   (item 35).
3. `SKILL.md`, § The Process (diagram) — upstream's node « Fix round R of 5: R≤3 resume implementer; R≥4 fresh
   implementer, more capable model » was replaced in the fork by « fresh implementer (findings verbatim); R≥4 more
   capable model ». Upstream 7.0.1 collapsed the fix loop's nodes into one, « Fix loop: read references/fix-loop.md
   before every round »; the fork's node reads « Fix loop, 5 fresh rounds max: read references/fix-loop.md before
   every round ».
4. `references/implementer-dispatch.md` (from `SKILL.md` § 1, item 35) — the bullet « Record the implementer's
   agent identity … fix-loop rounds 1-3 resume this agent » now records it for the three `SendMessage` cases, not
   for the fix loop.
5. `references/fix-loop.md` — « Rounds 1-3 — resume the original implementer » and « Rounds 4-5 — dispatch a fresh
   implementer » replaced by: every round a fresh implementer whose dispatch carries the findings verbatim, the
   commit range, the brief, the report file and the constraints file; rounds 1-3 on the implementer's model (or
   cheaper per Model Selection); rounds 4-5 escalate the fresh agent's model, same mechanism. « Every round,
   either way » becomes « Every round ». The scoped re-review is said to be a fresh agent. `SKILL.md` § 4 states
   the loop in one line (five rounds, fresh implementer and fresh re-reviewer, breaker, never fix yourself).
   **Gap-fill (not stated by CLAUDE.md):** the model of rounds 1-3 (the implementer's model, or cheaper per Model
   Selection for a single-file mechanical fix); `CLAUDE.md` is silent on it, upstream implied it by resuming the
   same agent.
6. `references/handling-reports.md` — `NEEDS_CONTEXT` is answered with `SendMessage` at once (upstream:
   re-dispatch). The first of the three `SendMessage` cases of rule 1 (`CLAUDE.md` names it). `SKILL.md` § 2 says
   it in one line. **Gap-fill (not stated by CLAUDE.md):** « at once » and the fallback — re-dispatch only if the
   agent can no longer be reached.
7. `references/rationalizations.md` (the table, moved out of `SKILL.md` by item 35) — the row « I'll fix it
   myself » ends with « Dispatch a fresh fix implementer » (upstream: « Resume the implementer »); a row added for
   « Resuming the implementer is cheaper ».
8. Removed in the 7.0.2 merge: it changed the § Example Workflow, which upstream 7.0.1 deleted (« repeated rules
   stated above it »).
9. `implementer-prompt.md`, § After Review Findings — « you will be resumed with the findings » replaced: a fresh
   implementer takes each fix round, and the fix implementer's instructions follow.

### Rule 2 — hand back around 100 tool calls

10. `implementer-prompt.md` — new section « Hand Back Around 100 Tool Calls » (the harness's usage line is
    authoritative, not the agent's count — « about 95 » for 117 measured in sub-lot 3.4; cut at the nearest step
    boundary before the threshold or a named cut point, never after — « ≈ 70 » passed at 88; commit a coherent
    state, state note, status `HANDOVER`; binds fix rounds too); § Report Format: the state note in the report,
    `HANDOVER` in the status list, when to use it.
11. `SKILL.md` § 2 — « one of four statuses » becomes five, `HANDOVER` among the « other statuses » that send to
    `references/handling-reports.md`, with a one-line summary. `references/handling-reports.md`, paragraph
    `HANDOVER`: ledger line (it names the round, implementation or fix round R, so that recovery knows which review
    comes next), fresh implementer on the state note, a fix round continued the same way, an agent cut by the
    usage limit with uncommitted work resumed instead. **Gap-fill (not stated by CLAUDE.md):** no review of a
    partial task (the task review, or the re-review of a fix round, waits until the implementer reports the work
    whole) and the round in the ledger line.
12. `SKILL.md` § 1 — the dispatch carries the hand-back rule (it is in the template), in one line;
    `references/implementer-dispatch.md` keeps the full bullet.
13. `SKILL.md`, § The Process (diagram) — a « Handed back unfinished (HANDOVER)? » diamond and a « Dispatch fresh
    implementer on the state note » node between the implementer and the review package.
14. `references/resuming.md` — a ledger whose task's last line is a handover: dispatch a fresh implementer on the
    state note; the round named on the line says which review follows. The diagram's second HANDOVER diamond,
    after the fix-round node, went with upstream's collapsed fix loop (item 3); the rule is in
    `references/fix-loop.md` and `references/handling-reports.md`.

### Rule 3 — a new controller session every two or three tasks

15. `references/session-boundary.md` (the former § « Session Boundary », item 35): the task boundary, bringing the
    plan, the ledger and the expected HEAD of the hand-over prompt up to date, telling the human partner to open a
    new session on the same prompt; a hand-over, not a check-in; the controller's one-hour cache and `/compact` or
    a new session as the partner's gesture. `SKILL.md` § 5 states it in one paragraph and names the file.
16. `SKILL.md`, « Continuous execution » — the session boundary added to the reasons to stop, as a hand-over and
    not a check-in.
17. `SKILL.md`, « Rulings, not stalls » — « does not wait on a human » becomes « … for a decision (the session
    boundary asks none) ». Contradiction found with rule 3.
18. `SKILL.md`, § When to Use, « vs. Executing Plans » — « never pause between tasks » becomes « pauses between
    tasks only at the session boundary ». Contradiction found with rule 3.
19. `SKILL.md`, § The Process (diagram) — a « Two or three tasks done this session? » diamond and a « Session
    boundary: read references/session-boundary.md » node, leading to a « New session setup » node (ledger check,
    read plan; no pre-flight review, which runs once before the first task of the plan) and not to the first Setup
    node.
20. Removed in the 7.0.2 merge: it added the session boundary to the § Example Workflow, which upstream 7.0.1
    deleted.

### Gap-fills of rule 1

24. **Gap-fill (not stated by CLAUDE.md).** `SKILL.md` § Setup (paragraph « The constraints file »), § 3 and
    `references/reviewer-dispatch.md` (reviewer inputs), `references/fix-loop.md` (fix-round text),
    `references/implementer-dispatch.md` — `CLAUDE.md` names « the constraints file » in the brief of a fix round
    but not who writes it. The controller creates it at Setup: one file in the plan's workspace,
    `constraints.md` (or `constraints-<batch>.md`), holding the binding Global Constraints of the plan and the
    spec, copied verbatim in substance, plus the known traps; every implementer, fix and reviewer dispatch names
    its path (upstream pasted a constraints block into the reviewer's dispatch). Controller's ruling (fix round 2):
    the path is named in every dispatch, the first implementer's included (`implementer-prompt.md`, new
    `[CONSTRAINTS_FILE]` line « Read it »), and in `task-reviewer-prompt.md` the `[GLOBAL_CONSTRAINTS]`
    placeholder (upstream: requirements « copied verbatim ») becomes `[CONSTRAINTS_FILE]`, a path the reviewer is
    told to read, with its description adjusted; the reviewer-input text says « the path », no longer « copied »
    or « block ». `re-review-prompt.md` has no constraints input.
25. **Gap-fill (not stated by CLAUDE.md).** `SKILL.md`, § The Task Loop, « Waiting on dispatched subagents » —
    « chase any that finished without reporting » (upstream) is spelled out: from its report file and the ledger,
    never a `SendMessage` to a finished agent, which is not one of the three cases; with no report, dispatch a
    fresh agent on the brief and whatever the report holds (that last clause in `references/fresh-agents.md`).
26. `SKILL.md` § Setup and `references/preflight.md` — the pre-flight scan runs once for the plan, not in every
    session (the diagram agrees, item 19; `references/resuming.md` says a new session runs none).
    `references/session-boundary.md` — « and you ask nothing else there » is not carried: a stop reason that
    arises at the boundary is raised as usual.

### Paths that break once copied

21. Script calls — upstream 7.0.0's `bash scripts/<name>` / « from this skill's directory », and 7.0.2's « by its
    absolute path, from the working tree you're executing in », become
    `bash ~/.claude/skills/subagent-driven-development/scripts/<name>` run from the repository root (the root of the working tree
    you're executing in): `SKILL.md` § Setup, § 1, § 2 (DONE), § 3; `references/fix-loop.md`,
    `references/final-review.md` (twice), `references/minor-rounds.md`, `references/implementer-dispatch.md`,
    `references/reviewer-dispatch.md`; `re-review-prompt.md` and `task-reviewer-prompt.md`, placeholders (7.0.2's
    added « run by its absolute path, from the working tree you're executing in » reads « run from the repository
    root » there). `SKILL.md` § Setup also says that the scripts take `-C DIR` and exit 2 outside a repository.
22. Sibling skills by name — the repository's own copies under `.claude/skills/`, by bare name: `SKILL.md` § When
    to Use (diagram: `subagent-driven-development`, `executing-plans`), § Setup (`using-git-worktrees`), § The Process (diagram:
    `finishing-a-development-branch`); `references/final-review.md` (`requesting-code-review`, whose
    `code-reviewer.md` is linked as `../../requesting-code-review/code-reviewer.md`, and
    `finishing-a-development-branch`). Upstream names them `superpowers:<name>`; until the 7.0.2 merge the fork did
    too, and named the code-reviewer template without a link, because the plugin's sibling path did not exist in
    the repository.

### Files added

23. `LICENSE` — the plugin's MIT text, unchanged. `UPSTREAM.md` — this file. The `references/` files the fork added
    are item 35.

### Owner's decisions of 2026-10-17 (after sub-lots 3.4 and 3.5)

Measured on 37 tasks with `.superpowers/verification/agent-tokens.py` and the reviewers' final messages: the
review loop was 60 % of the agents' cost; the 25 rounds after a Minor-only verdict cost 14 % of it, and their
re-reviews found no Important; the controller read up to 191 000 characters of hand-over prompt a session.

24. `references/minor-rounds.md` (item 35) — the bullet « Record Minor findings … Minor findings never enter the
    loop » (upstream, now in `references/fix-loop.md`: every Minor deferred to the final review) replaced by
    « Minor rounds »: in this repository a Minor is settled in its task (owner's rule); a round that leaves Minor
    findings only gets a fresh fix implementer and no re-review; the next task's reviewer verifies it (the plan's
    last task: the final review); its ledger lines; what it leaves open joins its own task's findings under the
    previous task's name. A Minor that no round can settle stays deferred with its reason. `references/fix-loop.md`
    names the route and the file; `SKILL.md` § 4 states it in one line.
25. `references/fix-loop.md`, the scoped re-review — when what is left open is Minor only, the loop ends on a minor
    round, not on another re-review (also in `references/minor-rounds.md`).
26. `SKILL.md` § 3 (reviewer inputs; the full text in `references/reviewer-dispatch.md` and
    `references/minor-rounds.md`), § 5 (a third completion line), § Final Review and `references/final-review.md`
    (the last task's minor round), § The Process (diagram: « Only Minor findings open? », the minor-round node
    « Minor round, no re-review: read references/minor-rounds.md », an « only Minor left » edge from the fix-loop
    node — upstream's collapse removed the fork's « Only Minor left? » diamond —, the first diamond renamed « Spec
    ✅, quality approved, no finding at all? », the reviewer node names the previous task's minor round).
27. `task-reviewer-prompt.md` — section « The Previous Task's Minor Round » under `[PREVIOUS_MINOR_ROUND]`, its
    output block, its placeholders (which point to `references/minor-rounds.md`), and « Reviewer returns ».
28. `references/handover-prompt.md` (the former § The Hand-over Prompt, item 35) — what the next prompt carries
    (entry state, tasks, the constraints that change, the traps that apply), the history in
    `<prompt name>-history.md` read on demand, about 40 000 characters. `SKILL.md` § 5 and
    `references/session-boundary.md` name it. **Gap-fill:** upstream has no hand-over prompt; the target size is
    the adaptation's own figure.
29. `SKILL.md`, frontmatter description and the paragraph under the title — the two decisions named.

### Prompt audit of 2026-12-13 (owner's decisions)

30. `references/rationalizations.md`, row « The fix was small, skip the re-review » — the re-review is for a round
    with a Critical or Important finding; a Minor-only round is verified by the next task's reviewer (aligned with
    the minor rounds, § « Owner's decisions of 2026-10-17 », items 24 and 25).
31. `task-reviewer-prompt.md`, § Calibration — a plan-mandated finding is ruled on by the controller (`SKILL.md`
    § 4 and `references/fix-loop.md`), no longer « the human decides »; the sentence asking to acknowledge what
    was done well is removed (the implementer never reads the review: every fix round is a fresh agent).
32. `implementer-prompt.md`, § Self-Review — « Is this my best work? » removed (a booster that names no check).

### Merge of 7.0.2 (2026-12-13)

33. `SKILL.md`, **Narration** — ends « At the end of each task and of each review round, write one line: what is
    done, what comes next. » (owner's decision, 2026-12-13).
34. `SKILL.md`, frontmatter description and the paragraph under the title — « the superpowers plugin's
    subagent-driven-development » (no `superpowers:` reference remains outside this file: the plugin is
    uninstalled), base 7.0.2, « calls the sibling skills of `.claude/skills/` by name ».
35. `SKILL.md` under 20,000 bytes (`wc -c`; it was 46,262 bytes before the merge) — beyond upstream's seven `references/`
    files, the fork moves out of the always-loaded part, each file named at the step that reads it, its text moved
    verbatim but for cross-references: `references/fresh-agents.md` (the measured reason of rule 1 and the chase of
    a finished agent), `references/minor-rounds.md` (the Minor rounds of § 4 and the next reviewer's verification),
    `references/session-boundary.md`, `references/handover-prompt.md`, `references/model-selection.md` (the whole
    section; `SKILL.md` keeps the least-powerful-model rule, the explicit model, the escalation and the final
    review's model), `references/rationalizations.md` (the table; `SKILL.md` keeps a pointer),
    `references/implementer-dispatch.md` (the bullets of § 1; `SKILL.md` keeps BASE, the brief command, the
    no-subagent and hand-back contracts, no parallel implementers) and `references/reviewer-dispatch.md` (the
    bullets of § 3; `SKILL.md` keeps the package command, the four inputs and the minor round, the ban on
    pre-judging). A rule that must hold after a compaction keeps its one-line statement in `SKILL.md`: the
    five-round cap and the breaker (§ 4), the hand-back (§ 1, § 2), fresh agents (§ The Task Loop), the session
    boundary (§ 5), the minor round (§ 4). New paragraph « References are read from disk, at the step that names
    them ». The process diagram declares its nodes by id with a `label` (upstream: the label is the id), to keep
    its size. Each reference opens « Part of subagent-driven-development (`SKILL.md` § …) » and says when it is read (upstream:
    « Part of superpowers:subagent-driven-development. »).
36. Upstream's `references/` files, adapted: `resuming.md` (the handover line, item 14; a minor round still to
    verify; a new session runs no pre-flight and finds the constraints file), `preflight.md` (once for the plan,
    item 26 of § « Gap-fills of rule 1 »), `handling-reports.md` (items 6 and 11), `fix-loop.md` (items 5, 24, 25,
    the fix implementer's HANDOVER of item 14), `final-review.md` (items 21, 22, 26; « Finish » is a `##` heading);
    `batching.md` and `cannot-verify.md` differ only by their header line.
37. `scripts/task-brief` — a task ID may hold hyphens as well as dots (`[A-Za-z0-9]+([.-][A-Za-z0-9]+)*`, and a
    sub-task's ID may extend the requested one with a hyphen), with its comment. 7.0.2's parser (#2459) stops an ID
    at its first hyphen: on this repository's plans, whose tasks are named `1.1-A` (about 357 headings),
    `task-brief PLAN 1.1-A` exited 3 and `task-brief PLAN 1.1` would have merged 1.1-A and 1.1-B in one brief;
    7.0.0 extracted them. The whole-ID comparison of 7.0.2 is kept (Task 6 never matches Task 6b).
38. `re-review-prompt.md` and `task-reviewer-prompt.md` — 7.0.2's placeholder additions (« run by its absolute
    path, from the working tree you're executing in ») taken in the fork's form, « run from the repository root »
    (item 21).
39. Made global on 2026-12-13 (owner's decision): moved from the Valinsight repository's `.claude/skills/valinsight-sdd/`
    to `~/.claude/skills/subagent-driven-development/` with the nine sibling skills, and renamed back to the
    upstream name. Script calls name `~/.claude/skills/subagent-driven-development/scripts/`, run from the root of
    the working tree; the description, the title and the paragraph under it no longer name a repository or its
    `CLAUDE.md` (a project's `CLAUDE.md` may add rules on top); `references/fresh-agents.md` and
    `references/minor-rounds.md` no longer say « this repository ». The rules themselves are unchanged: where this
    file says « `CLAUDE.md` », it means the Valinsight `CLAUDE.md` they were first written in.
40. Kept in its own repository on 2026-12-13 (owner's decision): `valdence-claude-skills`, cloned anywhere (on the
    owner's machine `C:\Github\valdence-claude-skills`), the ten skills under `skills/`. Its `./setup` links each
    folder into `~/.claude/skills/` — a junction on Windows, a symbolic link elsewhere — so the installed paths the
    skills name (`~/.claude/skills/subagent-driven-development/scripts/…`) are unchanged; `executing-plans/scripts`
    reaches `../../subagent-driven-development/scripts` through the installed folder, so both skills are installed
    together. The merge recipe below patches the repository, not `~/.claude/skills/`.

## Merging a future plugin version

The plugin is no longer installed: both versions come from a clone of <https://github.com/obra/superpowers>, whose
tags are `vX.Y.Z` (`git clone https://github.com/obra/superpowers <clone>`, or `git -C <clone> fetch --tags`).
With OLD the base above, NEW the target and `<repo>` the clone of `valdence-claude-skills` (patch it there, then
commit and push; the links of `~/.claude/skills/` show the result at once):

```
git -C <clone> diff --no-renames vOLD vNEW -- skills/subagent-driven-development \
  | patch -p3 --no-backup-if-mismatch -d <repo>/skills/subagent-driven-development
```

(`-p3` strips `a/skills/subagent-driven-development/`; the diff carries the files the new version adds or removes;
`--no-renames` keeps a moved file as a delete and an add, which `patch` applies; `--no-backup-if-mismatch` leaves no
`.orig` beside the skill.) Read the release notes of every version in between first
(`git -C <clone> show vNEW:RELEASE-NOTES.md`): they say why. Then look for rejects
(`find <repo>/skills/subagent-driven-development -name '*.rej'`), resolve each against the list above, delete it, run the
script checks (`task-brief` and `sdd-workspace` on a plan of `docs/superpowers/plans/` from the root of a repository,
`sdd-workspace` from outside a repository: exit 2; `~/.claude/skills/executing-plans/scripts/task-start` on a plan;
remove the workspaces they create under `.superpowers/sdd/`), check that `SKILL.md` stays under 20,000 bytes, and
update the base of this file. The other skills copied from the plugin (`executing-plans`, `requesting-code-review`
and the rest under `<repo>/skills/`) come from the same clone: `executing-plans/scripts` calls this skill's
scripts, so a change to their interface is merged in both.
