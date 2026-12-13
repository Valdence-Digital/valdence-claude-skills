# The Fix Loop

Part of subagent-driven-development (`SKILL.md` § 4). The task review reported spec ❌, a
Critical or Important finding, or a ⚠️ item you confirmed as a real gap. Read
this file again before every round.

Before the loop starts, two routes leave it immediately:

- **Minor findings** — when the review leaves Minor findings only, the task
  closes on a minor round: a fresh fix implementer and no re-review; the
  next task's reviewer verifies it. Read [minor-rounds.md](minor-rounds.md).
- A finding labeled plan-mandated — or any finding that conflicts with
  what the plan's text requires — is yours to rule on: weigh the finding
  against the plan text, decide with the spec as the binding authority, and
  ledger the ruling before you act on it. Do not dismiss the finding because
  the plan mandates it, and do not dispatch a fix that contradicts the plan
  without a recorded ruling.
Everything else enters the loop. A fix round is one fix dispatch plus one
scoped re-review. Five rounds maximum per task:

**Every round — a fresh implementer, from round 1.** Never resume the
original implementer (`SKILL.md`, Fresh agents, not resumed ones). The fix
dispatch carries the reviewer's findings verbatim, the commit range the
review saw (BASE..HEAD), the brief path, the report-file path, and the
constraints file — the one the controller wrote at Setup
(`<workspace>/constraints.md`, or the batch's), so every fresh agent reads
the same text — with this
framing: "A prior implementer built this task and a review found the
issues below; you own the fixes now. Read the report file for what was
built and tried." The report file is the persistent memory. A fix
implementer is an implementer: the hand-back rule binds it, and one that
hands back (HANDOVER) is continued by a fresh fix implementer on its state
note before the re-review ([handling-reports.md](handling-reports.md)).

**Rounds 1-3** take the model the task's implementer had, or a cheaper one
per Model Selection when the fix is single-file and mechanical.

**Rounds 4-5 — escalate the fresh implementer's model** to a more capable
one (per `SKILL.md`'s Model Selection), with the framing: "A prior implementer attempted
this task [N] times; you own it now. Read the report file for what was
tried." The mechanism does not change, only the model: a loop that survives
three fresh rounds usually means the problem is beyond that tier.

**Every round:** the implementer fixes, re-runs the tests
covering the amended code, appends its fix report to the same report file,
and returns the short contract. Before re-dispatching the reviewer, confirm
the fix report contains the covering tests, the command run, and the
output; dispatch the re-review once all three are present. Name the
covering test files in the fix message — a one-line fix does not need the
whole suite.

**The re-review is scoped, and a fresh agent.** Run
`bash ~/.claude/skills/subagent-driven-development/scripts/review-package PLAN_FILE FIX_BASE HEAD`
from the repository root, where FIX_BASE is the head the previous review saw, and dispatch a fresh reviewer on
[re-review-prompt.md](../re-review-prompt.md) with the findings list, the
brief, the report file, and the printed diff path. The re-reviewer verdicts
each finding ADDRESSED or NOT ADDRESSED and flags new breakage in the fix
diff only. New Critical/Important breakage in the fix diff joins the open
findings list. When what is left open is Minor only — new Minor breakage, a
Minor NOT ADDRESSED — the loop ends on a minor round
([minor-rounds.md](minor-rounds.md)), not on another
re-review. Out-of-scope observations go to the ledger as deferred
minors — they never extend the loop.

**After each round,** append to the ledger:
`Task <N>: fix round <R>/5 (<X> addressed, <Y> open — <finding one-liners>; commits <a7>..<b7>)`

Never fix findings yourself in the controller session — your context stays
clean for coordination, and controller fixes skip review.

**The breaker.** When round 5's re-review still leaves findings open, stop
dispatching. Adjudicate each open finding yourself — you hold the plan and
the cross-task context the reviewer lacks:

- **The reviewer is wrong, or the point is contestable:** park it —
  `Task <N>: parked — <finding> — Ruling: <why the code stands>`. The final
  review sees both sides.
- **Real, but nothing downstream builds on it:** park it the same way, with
  a ruling that says it's real and deferred.
- **Real and load-bearing** — a later task builds on it, or it reveals a
  plan defect: rule on the smallest change that unblocks the dependent work,
  ledger it as `Task <N>: Ruling: <finding> — <what you decided and why>`,
  and carry it into the next task's dispatch. Parking a structural failure
  silently lets every dependent task build on it. Stop only when the defect
  leaves every path forward a guess.

Adjudicate only at the cap. Adjudicating earlier to end a loop is
pre-judging with a different name. Every adjudication is a ledger entry —
a silent discard is forbidden.
