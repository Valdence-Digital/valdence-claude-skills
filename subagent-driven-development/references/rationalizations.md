# Common Rationalizations

Part of subagent-driven-development (`SKILL.md` § Common Rationalizations). Read it when you
catch yourself about to skip a review, fix a finding yourself, resume an
implementer, or drop a finding — and at every fix round, beside
[fix-loop.md](fix-loop.md).

| Excuse | Reality |
|--------|---------|
| "Close enough on spec compliance" | Reviewer found spec gaps = not done. Fix or hit the cap and adjudicate — those are the only exits. |
| "I'll fix it myself, dispatching is overhead" | Controller fixes pollute your context and skip review. Dispatch a fresh fix implementer. |
| "Resuming the implementer is cheaper — it already knows the code" | Its whole context is re-read at every tool call, and its five-minute cache is gone after a review: a resume writes it all again. Launching a fresh agent is about 1 % of the spend; the report file is its memory. |
| "One more round will converge" | Past the cap, rounds don't converge — the failure is structural. Adjudicate and route. |
| "The reviewer will just find something new anyway" | Scoped re-reviews verify fixes; they cannot wander. New findings on untouched code go to the ledger, not the loop. |
| "This finding is obviously wrong, I'll drop it" | You adjudicate only at the cap, and every ruling is a ledger entry. Silent discards are forbidden. |
| "The fix was small, skip the re-review" | Unreviewed fixes are how regressions land. Every round with a Critical or Important finding ends with a scoped re-review; a Minor-only round is verified by the next task's reviewer ([minor-rounds.md](minor-rounds.md)). |
| "Reviews slow the loop down" | The loop without reviews is just unverified churn. Reviews are the loop's brakes and steering. |
| "Ledger bookkeeping is overhead" | The ledger is what survives compaction. Controllers without one have re-dispatched entire completed task sequences. |
| "The implementer spawned its own reviewer — free extra assurance" | It's a duplicate seat reviewing the same diff; the task review is the gate. A worker-spawned reviewer is a defect to flag, not rigor. |
