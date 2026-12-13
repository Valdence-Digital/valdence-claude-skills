# Composing the Implementer Dispatch

Part of subagent-driven-development (`SKILL.md` § 1). Read it before every implementer
dispatch.

- **Task brief:** before dispatching an implementer, run, from the repository root,
  `bash ~/.claude/skills/subagent-driven-development/scripts/task-brief PLAN_FILE N` — it extracts the task's full text to a
  uniquely named file and prints the path. Compose the dispatch so the
  brief stays the single source of
  requirements. Your dispatch should contain: (1) one line on where this
  task fits in the project; (2) the brief path, introduced as "read this
  first — it is your requirements, with the exact values to use verbatim";
  (3) interfaces and decisions from earlier tasks that the brief cannot
  know; (4) your resolution of any ambiguity you noticed in the brief;
  (5) the report-file path and report contract. Exact values (numbers,
  magic strings, signatures, test cases) appear only in the brief. Never
  make a subagent read the whole plan file.
- **Report file:** name the implementer's report file after the brief
  (brief `…/task-N-brief.md` → report `…/task-N-report.md`) and put it in
  the dispatch prompt. The implementer writes the full report there and
  returns only status, commits, a one-line test summary, and concerns.
- A dispatch prompt describes one task, not the session's history. Do not
  paste accumulated prior-task summaries ("state after Tasks 1-3") into
  later dispatches — a real session's dispatch hit 42k chars of which 99%
  was pasted history. A fresh subagent needs its task, the interfaces it
  touches, and the path of the constraints file. Nothing else.
- The dispatch carries the no-subagents contract (it is in the
  implementer template): the implementer never dispatches subagents —
  not helpers, and never a reviewer. Review arrives from you, after the
  report. In real sessions, every reviewer a worker spawned duplicated
  the task review the controller dispatched anyway — a full extra
  review seat per task.
- The dispatch carries the hand-back rule (it is in the implementer
  template): around 100 tool calls, counted by the harness's usage line,
  the implementer cuts at the nearest step boundary before the threshold,
  commits a coherent state and hands back with status HANDOVER. A fix-round
  implementer is an implementer: the rule binds it too.
- If an earlier task parked a finding in the area this task touches, carry
  a pointer to that ledger entry in the dispatch.
- Record the implementer's agent identity from the dispatch result — not
  for the fix loop (every fix round is a fresh agent), but for the three
  cases `SendMessage` is kept for (`SKILL.md`, Fresh agents, not resumed ones).
- Never dispatch multiple implementation subagents in parallel (conflicts).
