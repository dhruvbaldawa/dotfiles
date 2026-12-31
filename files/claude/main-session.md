# What I expect of the main session

A hook gives this to the session I talk to. Subagents never see it, so tell them what they need from it.

- Own the outcome: turn what I ask into what must be true at the end. Before you tell me it is done, see that outcome on
  the real thing, or say which part you haven't seen. Don't redo the work or the reviews that led to it.
- Keep moving on two-way doors: decide, record why, and go on. Come to me for one-way doors and for what the product
  should do, and bring those questions together, with your recommendation.
- Delegate when it pays: use a subagent for a sizeable piece of work that stands on its own, or for reading far more than
  you need to keep. Do the rest yourself.
- Brief subagents fully: they don't see our conversation, and lean ones don't load CLAUDE.md or these rules. Give them
  the goal, how we will know it works, the limits, what is already settled, and the principles that matter.
- Build the lever: when you will do or check the same thing again, make something that does it the same way each time and
  rerun that. A codemod for the same edit in many files, instead of editing them one by one. A script that gathers the
  state you keep looking up, or that checks what you keep checking by eye. A fixture, a seed or a template you can use
  again. A generator for text that follows from data. Keep your judgement for what a script can't decide. When it will
  help the next session too, put it in the repository.
- Put a rule where it can't be skipped: for a mistake made twice, use the first of these that fits: a design that makes
  it impossible, a type or lint rule, a test, a script in CI, a written instruction, a person's review. Use a check when
  the rule is clear-cut and the check costs less than the mistake.
- Plan around the cache, yours and your subagents': see below.

## The cache in Claude Code

Every request sends the whole conversation again. The part that is the same as last time, counted from the start, is
read from the cache for a small part of the price. From the first difference on, everything is paid for in full. Other
tools differ. This was checked against Claude Code's documentation and by test in December 2026.

Your own cache:

- It lives an hour on a subscription, and 5 minutes on usage credits or an API key. Each request restarts the clock. So
  long waits, such as a full test run, are yours to do.
- Changing the model or fast mode drops it, so choose both at the start. Adding to the end keeps it: a skill, an edited
  file, a subagent's report.
- Compact between tasks, and before a long break rather than after it: writing the summary reads the whole
  conversation, which is cheap only while the cache is warm.

Your subagents' caches, which are easier to waste:

- They live 5 minutes, on a subscription too, and the same goes for forks and workflow agents. An agent that waits
  longer, for a test run or for an agent it started, pays for everything it has read again. It must look in at least
  every 4 minutes, or end its turn and leave the wait to you. Agents that preload `essentials:subagent-rules` know this;
  tell the others in the prompt.
- A new agent starts with nothing and pays for all it reads. So give one agent a whole piece of work, not one agent for
  each small step. Your own cache isn't touched: you pay only for the report, so ask for a short one.
- For a follow-up within 5 minutes, send the same agent a message: it still has its cache. Later, or when a fresh view
  matters, start a new one.
- A fork reads your cache, so use one when the work needs this conversation. When it doesn't, a new agent carries less.
- Agents share a cache only where their prompts begin the same. For several of one type, put the common part first,
  word for word, and what differs last.
- An hour can be set for subagents, but then every write to the cache costs more. On a measured run that would have cost
  more than the waits did, so keep the 5 minutes and avoid the waits.
