# The Hand-over Prompt

Part of subagent-driven-development (`SKILL.md` § 5). Read it whenever you
write or rewrite a hand-over prompt — at a session boundary, and when you
prepare the next sub-lot.

Every session opens on a hand-over prompt, and the controller reads it at
Setup each time — with a new session every two or three tasks, many times
for one sub-lot. Measured on sub-lots 3.4 and 3.5 (17 sessions): up to
191 000 characters read a session, 28 % of everything the controller read;
the 3.4 prompt had grown to 275 000 characters, the history of every
earlier sub-lot included. When you write the next prompt (owner's decision,
2026-10-17), it carries what the next sub-lot executes, nothing else:

- the entry state: branch, expected HEAD, the measured counts;
- the tasks, each with what the plan cannot say;
- the constraints that change — the rest stays in the workspace's
  constraints file, which the prompt names by path, never copied;
- the known traps that apply to these tasks.

The history — rulings, owner's answers and findings of earlier sub-lots,
traps of tasks already done, past measures — goes to a file beside the
prompt (`<prompt name>-history.md`), which the prompt names and the
controller searches on demand, never reads whole at Setup. Aim at about
40 000 characters; past that, move what is history out.
