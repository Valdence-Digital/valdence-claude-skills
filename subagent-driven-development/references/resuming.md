# Resuming From an Existing Ledger

Part of subagent-driven-development (`SKILL.md` § Setup). This plan's workspace already has
a ledger at `<workspace>/progress.md`.

If the ledger's first line names your plan file, tasks with a `Task <N>:
complete` line are DONE — do not re-dispatch them; resume at the first
task without one. A task whose last line is a fix round is mid-loop:
resume the loop at the next round (read [fix-loop.md](fix-loop.md) first).
A task whose last line is a handover is unfinished: dispatch a fresh
implementer on the state note ([handling-reports.md](handling-reports.md),
HANDOVER; the round the line names says which review follows). A task whose
completion line names a minor round still to verify hands that round to the
next task's reviewer ([minor-rounds.md](minor-rounds.md)). A ledger whose
first line names a different plan file — or a stray ledger at the old flat
path `.superpowers/sdd/progress.md` — is another plan's progress: leave it
in place and start your own, fresh.

A new session that starts here (the session boundary,
[session-boundary.md](session-boundary.md)) runs no pre-flight scan: that
scan ran once, before Task 1. It finds the constraints file in the
workspace and rewrites it only when the plan or the spec changed.
