# Fresh Agents, Not Resumed Ones

Part of subagent-driven-development (`SKILL.md` § The Task Loop). The rule and its three
cases are stated in `SKILL.md`; this file holds why. Read it before you
resume an agent for any reason other than the three cases.

**Fresh agents, not resumed ones.** Every fix round is a fresh implementer,
from the first round, and every re-review is a fresh reviewer. Measured on
a real project (198 sub-agents, the token counters of every request):
launching an agent is about 1 % of what is spent; the context re-read at
every tool call is the rest. Implementers resumed round after round reached
the context limit (eight were compacted), and the rounds run in a resumed
agent were 48 % of the sub-agents' cost. A sub-agent's cache lasts five
minutes, so a resume after a review writes its whole context again. Resuming
an agent (`SendMessage`) is kept for three cases only:

- answering a question an agent asked during its own pass (`NEEDS_CONTEXT`);
- stopping or redirecting an agent that is running;
- resuming an agent that holds uncommitted work (cut by the usage limit).

A finished agent is none of the three: to chase one that finished without
reporting, read its report file and the ledger; if it left no report,
dispatch a fresh agent on the brief and whatever the report file holds.
