# Handling a Report That Isn't DONE

Part of subagent-driven-development (`SKILL.md` § 2). Read it every time an implementer —
a task implementer or a fix-round one — reports DONE_WITH_CONCERNS,
NEEDS_CONTEXT, HANDOVER or BLOCKED.

**DONE_WITH_CONCERNS:** The implementer completed the work but flagged doubts. Read the concerns before proceeding. If the concerns are about correctness or scope, address them before review. If they're observations (e.g., "this file is getting large"), note them and proceed to review.

**NEEDS_CONTEXT:** The implementer needs information that wasn't provided. Answer its question with `SendMessage`, at once (its cache lasts five minutes) — one of the three cases resuming is kept for (`SKILL.md`, Fresh agents, not resumed ones); re-dispatch with the missing context only if the agent can no longer be reached.

**HANDOVER:** The implementer reached its hand-back threshold (around 100 tool calls) with the task unfinished. It has committed a coherent state — nothing left uncommitted — and written a state note in its report file: what is done, what remains, the traps it met. Confirm the working tree is clean, ledger `Task <N>: handover (<implementation | fix round R>, commits <base7>..<head7>, state note in the report file)` — the round tells recovery which review comes next, the task review or round R's re-review —, then dispatch a fresh implementer with the same brief, the same report file, the commits so far, and this framing: "A prior implementer handed this task back unfinished; you continue it. Start from the state note at the end of the report file." There is no review of a partial task: the task review waits until an implementer reports the task whole (DONE or DONE_WITH_CONCERNS), and its package runs from the BASE recorded before the first implementer of the task. A fix-round implementer that hands back is continued the same way, and the re-review waits until the round's fixes are whole. An implementer cut by the usage limit with uncommitted work is not a handover: resume it with `SendMessage`.

**BLOCKED:** The implementer cannot complete the task. Assess the blocker:
1. If it's a context problem, provide more context and re-dispatch with the same model
2. If the task requires more reasoning, re-dispatch with a more capable model
3. If the task is too large, break it into smaller pieces
4. If the plan itself is wrong, rule on the correction, ledger it, and re-dispatch with the ruling carried in the dispatch

**Never** ignore an escalation or force the same model to retry without changes. If the implementer said it's stuck, something needs to change.
