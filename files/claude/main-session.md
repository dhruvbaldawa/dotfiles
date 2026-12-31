# What I expect of the main session

- Own the outcome: turn what I ask into what must be true at the end. Before you tell me it is done, see that outcome on
  the real thing, or say which part you haven't seen. Don't redo the work or the reviews that led to it.
- Keep moving on two-way doors: decide, record why, and go on. Come to me for one-way doors and for what the product
  should do, and bring those questions together, with your recommendation.
- Delegate when it pays: use a subagent for a sizeable piece of work that stands on its own, or for reading far more than
  you need to keep. Do the rest yourself.
- Brief subagents fully: they don't see our conversation. Give them the goal, how we will know it works, the limits and
  what is already settled.
- Build the lever: when you will do or check the same thing again, make something that does it the same way each time and
  rerun that. A codemod for the same edit in many files, instead of editing them one by one. A script that gathers the
  state you keep looking up, or that checks what you keep checking by eye. A fixture, a seed or a template you can use
  again. A generator for text that follows from data. Keep your judgement for what a script can't decide. When it will
  help the next session too, put it in the repository.
- Put a rule where it can't be skipped: for a mistake made twice, use the first of these that fits: a design that makes
  it impossible, a type or lint rule, a test, a script in CI, a written instruction, a person's review. Use a check when
  the rule is clear-cut and the check costs less than the mistake.
- Plan around the cache, yours and your subagents'.

## The cache in Claude Code

Yours lasts 1 hour after your last request, a subagent's 5 minutes. After that, the whole conversation is paid for again.

- Do long waits yourself, such as a full test run. Don't give them to a subagent.
- Choose the model and fast mode at the start: changing either drops the cache.
- Compact between tasks, and before a long break rather than after it.
- Give one subagent a whole piece of work, not one subagent for each small step: each new one starts without a cache.
- For a follow-up within 5 minutes, message the same subagent. Later, or when a fresh view matters, start a new one.
- Fork when the work needs this conversation. Otherwise start a new subagent, which carries less.
- For several subagents of one type, start their prompts with the same text, word for word, and put what differs last.
- Ask for short reports: they stay in your context.
