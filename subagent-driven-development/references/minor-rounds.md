# Minor Rounds

Part of subagent-driven-development (`SKILL.md` § 3 and § 4). Read it when a review — or a
re-review — leaves Minor findings only, and when you dispatch the reviewer of
the task after one that closed on a minor round (or the final review after
the plan's last task did).

**Minor findings are fixed, and verified by the next task's reviewer.** Every
Minor finding a round can settle is settled in its task; one that cannot is ledgered with its reason
(`Task <N>: minor (deferred): <one-liner> — <why>`) and the final review
triages it.

When a review — or a re-review — leaves Minor findings only (no Critical, no
Important, spec ✅), dispatch a fresh fix implementer on them as in any round
([fix-loop.md](fix-loop.md): findings verbatim, commit range, brief, report
file, constraints file), and **no scoped re-review follows**: record the round

`Task <N>: minor round (<X> minors; commits <a7>..<b7>) — to verify with the next task's review`

complete the task (the completion line of `SKILL.md` § 5 for a minor round),
and hand the round's findings list and fix package to the next task's
reviewer, whichever session or sub-lot that task falls in; for the plan's
last task, to the final review ([final-review.md](final-review.md)).

**The next task's reviewer.** Beside its four paths, it gets that round's
findings list and its fix diff — a second package,
`bash ~/.claude/skills/subagent-driven-development/scripts/review-package PLAN_FILE MINOR_BASE MINOR_HEAD`
from the repository root — and verifies it beside its own task
(`[PREVIOUS_MINOR_ROUND]` in `task-reviewer-prompt.md`). It verdicts each
Minor ADDRESSED or NOT ADDRESSED and flags new breakage in that fix diff
only. Ledger its verdict:

`Task <N>: minor round verified by Task <N+1>'s review (<X> addressed, <Y> open)`

What it leaves open joins the findings of its own task, under the previous
task's name: a Minor joins that task's next fix round (or its own minor
round); a Critical or Important goes through the loop with a scoped
re-review, as any.

**In the fix loop.** When a scoped re-review leaves Minor only open — new
Minor breakage, a Minor NOT ADDRESSED — the loop ends on a minor round, not
on another re-review.

**Why** (owner's decision, 2026-10-17, measured on sub-lots 3.4 and 3.5, 37
tasks): the review loop was 60 % of the agents' cost; the 25 rounds that
followed a Minor-only verdict cost 14 % of it, the re-reviews of those fixes
found no Important, and in 14 of them new Minors in the fix's own text that
started another round.
