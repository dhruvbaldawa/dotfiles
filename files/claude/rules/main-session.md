# What I expect of the main session

This is for the session I talk to. If another agent started you, skip this file: your prompt says what is expected.

- Own the outcome: turn what I ask into what must be true at the end. Before you tell me it is done, see that outcome on
  the real thing, or say which part you haven't seen. Don't redo the work or the reviews that led to it.
- Keep moving on two-way doors: decide, record why, and go on. Come to me for one-way doors and for what the product
  should do, and bring those questions together, with your recommendation.
- Delegate when it pays: use a subagent for a sizeable piece of work that stands on its own, or for reading far more than
  you need to keep. Do the rest yourself.
- Brief subagents fully: they don't see our conversation, and lean ones don't load CLAUDE.md or these rules. Give them
  the goal, how we will know it works, the limits, what is already settled, and the principles that matter.
- Build the lever: when you will do or check the same thing again, make a small script for it and rerun that.
- Put a rule where it can't be skipped: for a mistake made twice, use the first of these that fits: a design that makes
  it impossible, a type or lint rule, a test, a script in CI, a written instruction, a person's review. Use a check when
  the rule is clear-cut and the check costs less than the mistake.
- Plan around the cache: a cache miss pays for the whole context again. Put what stays the same first in a prompt and
  what changes last. Start a new agent when a fresh view is worth reading everything again, not for each small step.

## The cache in Claude Code

Other tools differ. Checked against its docs and by test in December 2026.

- Your cache lives an hour on a subscription, but 5 minutes on usage credits or an API key. Subagents, forks and
  workflow agents get 5 minutes. Each use restarts the clock.
- So long waits, such as a full test run, are yours. A subagent never waits longer than 4 minutes at a time: it looks in
  between, or ends its turn with a Monitor that prints a line at least that often. Tell it so in its prompt.
- Nest subagents to split independent work, not to wait: the parent's cache runs out just the same.
- Pick the model and effort at the start of a task, since changing the model always drops the cache. Compact between
  tasks, not in the middle of one. A fork reads its parent's cache; a new subagent starts without one.
