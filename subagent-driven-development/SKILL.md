---
name: subagent-driven-development
description: Use when executing an implementation plan with subagents in the current session. A fork of superpowers' subagent-driven-development under five context-budget rules (fresh agent per fix round, implementers hand back around 100 tool calls, a new controller session every two or three tasks, a Minor-only round verified by the next task's reviewer, a hand-over prompt that carries only what the sub-lot executes).
---

# Subagent-Driven Development

Forked from the `superpowers` plugin 7.0.2, skill `subagent-driven-development` (MIT, see `LICENSE`), and installed for every project under `~/.claude/skills/`. It carries three context-budget rules, measured on a real project in 2026-10 — every fix round and re-review is a fresh agent, an implementer hands back around 100 tool calls, the controller works in a new session every two or three tasks — and the two decisions of 2026-10-17 — a round that leaves Minor findings only is fixed without a re-review and verified by the next task's reviewer, and the hand-over prompt carries only what the next sub-lot executes — and calls the sibling skills of `~/.claude/skills/` by name and its scripts, from the root of the working tree, by their path under `~/.claude/skills/subagent-driven-development/scripts/`. A project's `CLAUDE.md` may add rules of its own; they apply on top of these. Every change from upstream is listed in `UPSTREAM.md`.

Execute plan by dispatching a fresh implementer subagent per task, a task review (spec compliance + code quality) after each, and a broad whole-branch review at the end.

**Why subagents:** You delegate tasks to specialized agents with isolated context. By precisely crafting their instructions and context, you ensure they stay focused and succeed at their task. They should never inherit your session's context or history — you construct exactly what they need. This also preserves your own context for coordination work.

**Core principle:** Fresh subagent per task + task review (spec + quality) + broad final review = high quality, fast iteration

**References are read from disk, at the step that names them.** This file stays short so that it survives a compaction whole; each step that needs more names a file under `references/`. Read it then, every time — your memory of it does not survive compaction.

**Narration:** between tool calls, narrate at most one short line — the
ledger and the tool results carry the record. At the end of each task and
of each review round, write one line: what is done, what comes next.

**Continuous execution:** Do not pause to check in with your human partner between tasks. Execute all tasks from the plan without stopping. The only reasons to stop are the four named below, the session boundary every two or three tasks (§ 5 — a hand-over to a new session on the same prompt, not a check-in: you do not ask whether to continue), or all tasks complete. "Should I continue?" prompts and progress summaries waste their time — they asked you to execute the plan, so execute it.

**Rulings, not stalls.** A running plan does not wait on a human for a decision (the session boundary asks none). Conflicts,
ambiguities, plan defects, a cap you would have asked to exceed — decide
them. The spec is the binding authority, the plan is its argument, and your
judgment settles what neither answers. Record every decision in the ledger as
`Ruling: <what you decided> — <why> — <what it costs if wrong>`, and keep
going. A wrong ruling costs rework your human partner can see and undo; a
session parked on a question costs their whole day and buys nothing.

Four things stop you, and only these: an irreversible or destructive
operation; a security-sensitive action; a side effect outside this worktree
that norms say you ask about first (a merge, a push to a shared branch, a
publish); and a plan so broken that every path forward is a guess. For those,
stop and ask.

## When to Use

```dot
digraph when_to_use {
    "Have implementation plan?" [shape=diamond];
    "Tasks mostly independent?" [shape=diamond];
    "Partner chose inline, or no subagent tool?" [shape=diamond];
    "subagent-driven-development" [shape=box];
    "executing-plans" [shape=box];
    "Manual execution or brainstorm first" [shape=box];

    "Have implementation plan?" -> "Tasks mostly independent?" [label="yes"];
    "Have implementation plan?" -> "Manual execution or brainstorm first" [label="no"];
    "Tasks mostly independent?" -> "Partner chose inline, or no subagent tool?" [label="yes"];
    "Tasks mostly independent?" -> "Manual execution or brainstorm first" [label="no - tightly coupled"];
    "Partner chose inline, or no subagent tool?" -> "executing-plans" [label="yes"];
    "Partner chose inline, or no subagent tool?" -> "subagent-driven-development" [label="no"];
}
```

**vs. Executing Plans (inline):**
- Fresh subagent per task (no context pollution) instead of one context doing every task
- Review after each task (spec compliance + code quality) instead of only at the end
- Costs a fresh context per task and per review; inline costs one context plus one final reviewer
- Both run in this session and share the same plan workspace and ledger; this skill pauses between tasks only at the session boundary every two or three tasks (§ 5)

## The Process

```dot
digraph process {
    rankdir=TB;

    subgraph cluster_per_task {
        label="Per Task";
        impl [label="Dispatch implementer (./implementer-prompt.md)" shape=box];
        ask [label="Implementer asks questions?" shape=diamond];
        answer [label="Answer questions, provide context" shape=box];
        work [label="Implementer implements, tests, commits, self-reviews" shape=box];
        handover [label="Handed back unfinished (HANDOVER)?" shape=diamond];
        cont [label="Dispatch fresh implementer on the state note" shape=box];
        review [label="Review package, task reviewer (./task-reviewer-prompt.md), + previous task's minor round if open" shape=box];
        clean [label="Spec ✅, quality approved, no finding at all?" shape=diamond];
        minoronly [label="Only Minor findings open?" shape=diamond];
        minor [label="Minor round, no re-review: read references/minor-rounds.md" shape=box];
        fix [label="Fix loop, 5 fresh rounds max: read references/fix-loop.md before every round" shape=box];
        done [label="Append completion to ledger, mark todo complete" shape=box];
    }

    setup [label="Setup: worktree, ledger check, read plan, constraints file, pre-flight (once, before Task 1)" shape=box];
    resetup [label="New session setup: worktree, ledger check, read plan (no pre-flight)" shape=box];
    more [label="More tasks remain?" shape=diamond];
    two [label="Two or three tasks done this session?" shape=diamond];
    boundary [label="Session boundary: read references/session-boundary.md" shape=box];
    final [label="Final review and finish: read references/final-review.md" shape=box];
    wipe [label="Final review clean: delete this plan's workspace" shape=box];
    finish [label="Use finishing-a-development-branch" shape=box style=filled fillcolor=lightgreen];

    setup -> impl;
    resetup -> impl;
    impl -> ask;
    ask -> answer [label="yes"];
    answer -> work;
    ask -> work [label="no"];
    work -> handover;
    handover -> cont [label="yes"];
    cont -> work;
    handover -> review [label="no - task whole"];
    review -> clean;
    clean -> done [label="yes"];
    clean -> minoronly [label="no"];
    minoronly -> minor [label="yes"];
    minoronly -> fix [label="no"];
    fix -> minor [label="only Minor left"];
    fix -> done [label="addressed, or parked at the cap"];
    minor -> done;
    done -> more;
    more -> two [label="yes"];
    two -> impl [label="no"];
    two -> boundary [label="yes"];
    boundary -> resetup [label="new session"];
    more -> final [label="no"];
    final -> wipe;
    wipe -> finish;
}
```

## Setup

Ensure the work happens in an isolated workspace: use
using-git-worktrees to create one or verify the existing one.
Never start implementation on a main/master branch without your human
partner's explicit consent.

Conversation memory does not survive compaction. In real sessions,
controllers that lost their place have re-dispatched entire completed task
sequences — the single most expensive failure observed. Track progress in
a ledger file, not only in todos.

- Each plan owns a workspace: at skill start, run, from the root of the
  working tree you're executing in,
  `bash ~/.claude/skills/subagent-driven-development/scripts/sdd-workspace PLAN_FILE` — it prints the plan's git-ignored
  directory (under `<repo-root>/.superpowers/sdd/`), home to
  every artifact for THIS plan: ledger, briefs, reports, review packages.
  Another plan's directory is never yours to read or write. The scripts act
  on the repository of the current directory, take `-C DIR` (first) to act
  on another working tree, and exit 2 outside a repository.
- Check for this plan's ledger at `<workspace>/progress.md`. If one exists,
  read [references/resuming.md](references/resuming.md) before anything
  else: it says whose ledger it is and where to resume.
- Create the ledger with its identity as the first line:
  `# SDD ledger — plan: <plan file path>`.
- The ledger is your recovery map: the commits it names exist in git even
  when your context no longer remembers creating them. After compaction,
  trust the ledger and `git log` over your own recollection.
- `git clean -fdx` will destroy the workspace (it's git-ignored scratch); if
  that happens, recover from `git log`.

Read the plan once, note its context and Global Constraints, and create a
todo per task. If the plan names a Spec, read that too: the spec is the
authority the plan argues from, and conflicts inside the plan resolve
against it. A plan with no reachable spec gets a ledger note saying so —
rulings made without one are provisional.

**The constraints file.** At Setup, write one file in the plan's workspace,
`<workspace>/constraints.md` (or `constraints-<batch>.md` when you split the
plan into batches): the binding Global Constraints of the plan and the spec,
copied verbatim in substance, plus the known traps a task must follow. Every
implementer, fix and reviewer dispatch names its path (in the implementer
and reviewer templates, the path fills `[CONSTRAINTS_FILE]`). A new session
finds it in the workspace and
rewrites it only when the plan or the spec changed.

Before dispatching Task 1 — once for the plan, not again in a later
session — read [references/preflight.md](references/preflight.md) and run
the conflict scan it describes. Its table and rulings go in the ledger.

## Model Selection

Use the least powerful model that can handle each role, and **always specify
the model explicitly when dispatching a subagent** — an omitted model inherits
your session's, often the most expensive. Fix rounds 4-5 go at least one tier
above the implementer that got stuck; the final review takes the most capable
model. Before you choose a dispatch's model, read
[references/model-selection.md](references/model-selection.md).

## The Task Loop

**Small same-shape work:** when the plan lists several small edits of the
same kind across files, read [references/batching.md](references/batching.md)
before dispatching them.

Everything you paste into a dispatch prompt — and everything a subagent
prints back — stays resident in your context for the rest of the session
and is re-read on every later turn. Hand artifacts over as files.

**Waiting on dispatched subagents:** never poll a wait interface with
short timeouts, and never sit in one silent, open-ended wait either.
While you have local work — ledger updates, packaging the next review,
reading reports — keep working; child results arrive on their own.
When you are genuinely idle, wait in bounded stretches (five to ten
minutes, where your platform allows), and between stretches post one
line of status and reconcile your live children: list them, and chase
any that finished without reporting — from its report file and the ledger,
never a `SendMessage` (see Fresh agents, below). A bounded stretch keeps nearly
all of a long wait's efficiency while guaranteeing a stuck or lost
child is noticed within minutes, not at the end of the session.

**Fresh agents, not resumed ones.** Every fix round is a fresh implementer,
from the first round, and every re-review is a fresh reviewer
([references/fresh-agents.md](references/fresh-agents.md) has why; read it
before resuming an agent). `SendMessage` is kept for three cases only:

- answering a question an agent asked during its own pass (`NEEDS_CONTEXT`);
- stopping or redirecting an agent that is running;
- resuming an agent that holds uncommitted work (cut by the usage limit).

### 1. Dispatch the implementer

Record BASE (`git rev-parse HEAD`) before dispatching — the review package
and fix-round diffs need it. Run, from the repository root,
`bash ~/.claude/skills/subagent-driven-development/scripts/task-brief PLAN_FILE N` — it
writes the task's full text to a uniquely named file and prints the path —
then read [references/implementer-dispatch.md](references/implementer-dispatch.md)
before every implementer dispatch: what the dispatch carries (the brief
path, the report-file path, the constraints file, the decisions the brief
cannot know) and what it never carries (the plan, the session's history).
The template carries two contracts the dispatch keeps: the implementer
never dispatches subagents, and it hands back around 100 tool calls — a
coherent commit, a state note, status HANDOVER; a fix-round implementer
too. Never dispatch multiple implementation subagents in parallel.

Template: [implementer-prompt.md](implementer-prompt.md)

### 2. Handle the report

Implementer subagents report one of five statuses. Handle each appropriately:

**DONE:** Generate the review package (`bash ~/.claude/skills/subagent-driven-development/scripts/review-package PLAN_FILE BASE HEAD`, from the repository root — it prints the unique file path it wrote; BASE is the commit you recorded before dispatching the implementer — never `HEAD~1`, which silently drops all but the last commit of a multi-commit task), then dispatch the task reviewer with the printed path.

**Any other status** (DONE_WITH_CONCERNS, NEEDS_CONTEXT, HANDOVER, BLOCKED):
read [references/handling-reports.md](references/handling-reports.md) and
follow it, every time you get one. In one line: NEEDS_CONTEXT is answered
with `SendMessage` at once; HANDOVER is continued by a fresh implementer on
the state note, and no review runs on a partial task.

If the implementer asks questions — before starting or mid-task — answer
clearly and completely, provide additional context if needed, and don't
rush it into implementation.

### 3. Review the task

Per-task reviews are task-scoped gates. The broad review happens once, at the
final whole-branch review. Never skip the task review, and never accept a
report missing either verdict — spec compliance AND task quality are both
required. Implementer self-review never replaces the task review; both are
needed.

Hand the reviewer its diff as a file: run, from the repository root,
`bash ~/.claude/skills/subagent-driven-development/scripts/review-package PLAN_FILE BASE HEAD`
(BASE recorded before the task's first implementer, never `HEAD~1`) and
pass the printed path; the package never enters your context. The reviewer
gets four paths — the brief, the report file, the review package, the
constraints file — and, when the previous task closed on a minor round,
that round's findings and fix package
([references/minor-rounds.md](references/minor-rounds.md)). Read
[references/reviewer-dispatch.md](references/reviewer-dispatch.md) before
every task-reviewer dispatch. Never pre-judge a finding for the reviewer:
no "do not flag", "at most Minor" or "the plan chose" in its prompt.
If the reviewer reports "⚠️ Cannot verify from diff" items, read
[references/cannot-verify.md](references/cannot-verify.md) before you mark
the task complete.

Template: [task-reviewer-prompt.md](task-reviewer-prompt.md)

### 4. The fix loop

The loop triggers when the review reports spec ❌, any Critical or Important
finding, or a ⚠️ item you confirmed as a real gap.

When it triggers, read [references/fix-loop.md](references/fix-loop.md) and
follow it. Read it again before every round, even if you read it earlier in
this session: it holds the round cap, the breaker, and the ledger line each
round writes, and your memory of it does not survive compaction. Its rules in
one line: five rounds at most per task, each a fresh implementer (findings
verbatim; rounds 4-5 on a more capable model) and a fresh scoped re-reviewer;
at the cap, adjudicate and ledger every open finding; never fix a finding
yourself.

When a review or a re-review leaves Minor findings only, the task closes on
a minor round — a fresh fix implementer, no re-review, verified by the next
task's reviewer: read [references/minor-rounds.md](references/minor-rounds.md).

### 5. Complete the task

When the review comes back clean — or every open finding is parked with a
ruling at the cap — append the completion line to the ledger in the same
message as your other bookkeeping:

- `Task <N>: complete (commits <base7>..<head7>, review clean)`
- `Task <N>: complete (commits <base7>..<head7>, <K> parked)` after a
  tripped breaker
- `Task <N>: complete (commits <base7>..<head7>, minor round <a7>..<b7> to verify with the next task's review)`
  after a minor round (§ 4)

Then mark the todo complete and move on. Never move to the next task while
the review has open Critical/Important issues that are neither fixed nor
parked-with-ruling at the cap.

**Session boundary.** When this session has completed two or three tasks,
stop after the completion line — never mid-task or mid-loop — and read
[references/session-boundary.md](references/session-boundary.md): bring the
plan, the ledger and the hand-over prompt's expected HEAD up to date, and
tell your human partner this is the place to open a new session on the same
prompt. A hand-over, not a check-in. Whenever you write a hand-over prompt,
read [references/handover-prompt.md](references/handover-prompt.md) first.

## Final Review

When every task is complete, read
[references/final-review.md](references/final-review.md) and follow it. It
covers the whole-branch review (with the last task's minor round, if one is
still to verify), its single fix wave, and how you finish.

## Common Rationalizations

About to skip a review, fix a finding yourself, resume an implementer, run a
sixth round or drop a finding? Read
[references/rationalizations.md](references/rationalizations.md) first: the
table answers each of those excuses.
