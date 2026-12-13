# Dispatching the Task Reviewer

Part of subagent-driven-development (`SKILL.md` § 3). Read it before every task-reviewer
dispatch.

- Hand the reviewer its diff as a file: run, from the repository root,
  `bash ~/.claude/skills/subagent-driven-development/scripts/review-package PLAN_FILE BASE HEAD` and pass the reviewer the file path
  it prints (or, without bash: `git log --oneline`, `git diff --stat`,
  and `git diff -U10` for the range, redirected to one uniquely named
  file). The output never enters your own context, and the reviewer sees
  the commit list, stat summary, and full diff with context in one Read
  call. Use the BASE you recorded before dispatching the implementer —
  never `HEAD~1`, which silently truncates multi-commit tasks. Never
  dispatch a task reviewer without a diff file.
- **Reviewer inputs:** the task reviewer gets four paths — the same brief
  file, the report file, the review package, and the constraints file
  (`SKILL.md` § Setup). When the previous task closed on a minor round
  ([minor-rounds.md](minor-rounds.md)), it also gets that round's findings list and its fix diff — a
  second package, `review-package PLAN_FILE MINOR_BASE MINOR_HEAD` — and
  verifies it beside its own task (`[PREVIOUS_MINOR_ROUND]` in the
  template).
- The constraints file is the reviewer's attention lens. You wrote it at
  Setup from the plan's Global Constraints section or the spec, and the
  reviewer's dispatch names its path: exact values, exact formats, and the
  stated relationships between components ("same layout as X", "matches
  Y"). The reviewer's template already carries the process rules (YAGNI,
  test hygiene, review method) — the constraints file is for what THIS
  project's spec demands.
- Do not add open-ended directives like "check all uses" or "run race tests
  if useful" without a concrete, task-specific reason
- Do not ask a reviewer to re-run tests the implementer already ran on the
  same code — the implementer's report carries the test evidence
- Do not pre-judge findings for the reviewer — never instruct a reviewer to
  ignore or not flag a specific issue. If you believe a finding would be a
  false positive, let the reviewer raise it and adjudicate it in the review
  loop. If the prompt you are writing contains "do not flag," "don't treat X
  as a defect," "at most Minor," or "the plan chose" — stop: you are
  pre-judging, usually to spare yourself a review loop.
