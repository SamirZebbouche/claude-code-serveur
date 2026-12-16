---
name: ai-pressure-test-practice
description: "Use when creating a rule or a skill for agents, or changing what one makes them do — run realistic scenarios on a fresh agent without it first, write it against the failures observed, then check that it changes the behaviour."
---

<!-- ai-core:ai-pressure-test-practice@v1 -->
## Rule
A practice is code for agents: test it like code. No new rule, and no change to what a rule makes agents
do, without a scenario seen failing without it and passing with it.

## Steps
1. **Write the scenarios**: a few realistic tasks where the practice should change what the agent does.
   Add pressure where agents cut corners: a "quick fix" under time pressure, work already sunk, an
   authority asking to skip a step, a plausible shortcut.
2. **Baseline (red)**: run each scenario on a fresh agent that does not have the practice, a subagent or a
   new session, never the context that wrote it. Record what it does and its justifications, word for word.
3. **Write against what you saw**: address the observed failures and the excuses as they were phrased, not
   imagined ones.
4. **Green**: rerun the scenarios with the practice loaded. The behaviour must change as intended; if not,
   rewrite and rerun.
5. **Close the loopholes**: each new excuse the agent finds gets an explicit answer in the practice, then
   the scenarios run again.
6. **Trim**: remove lines one by one and rerun; a line whose removal changes nothing is a no-op.
7. **Keep the scenarios** with the practice (its examples), so a later amendment runs them again.

## Why
A rule that has never been seen changing an agent's behaviour may be decoration, or may fail exactly under
the pressure it was written for. Reviewing prose catches style; only a run shows whether an agent obeys,
and which excuse it uses when it does not.

## When to apply
New practices, and amendments that change what agents do. Not for a wording fix that changes no
behaviour, nor for project-specific notes.
<!-- /ai-core:ai-pressure-test-practice -->

## In this project
No project-specific notes.
