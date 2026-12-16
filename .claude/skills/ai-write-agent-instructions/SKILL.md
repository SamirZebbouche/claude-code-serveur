---
name: ai-write-agent-instructions
description: "Use when writing or editing a rule, a skill or an instruction file for coding agents — describe when it applies, say what to do, give each step a completion criterion, and keep only the lines that change behaviour."
---

<!-- ai-core:ai-write-agent-instructions@v2 -->
## Rule
- **The description says when, not how.** Start with "Use when…" and name the situations, symptoms and
  requests that call for it. Never summarise the procedure there: an agent that reads a summary acts on it
  and skips the body.
- **Say what to do.** State the expected behaviour in positive terms; a prohibition alone names the unwanted
  behaviour and primes it. Keep "never" for hard limits, each paired with what to do instead.
- **Use the leading word.** When a well-known term carries the whole behaviour (TDD, tracer bullet,
  expand–contract, tell don't ask), name it instead of re-explaining it in a paragraph.
- **Give every step a completion criterion**: how the agent knows the step is done before moving on.
- **Do not restate the environment.** What the code, the configuration or the tools already say is a cache
  that goes stale; point to the source instead.
- **Place a rule by the cost of a miss.** A rule whose violation is hard to undo (a branch, a push, a
  deletion, a confidentiality limit) goes in the always-loaded instruction file. A skill loads only when its
  description matches the task in hand, so it cannot guard an action the agent takes before it thinks of
  that task.
- **Keep only the lines that change behaviour.** A line whose removal changes nothing in a test scenario is
  a no-op: cut it. Move bulky detail into reference files read on demand.

## Why
Agents follow instructions literally and read them under a tight context budget. A description that
summarises lets the agent skip the real procedure; prohibitions without an alternative leave it guessing;
steps without an end condition are half done or never done. A rule that sits in a skill not yet loaded
protects nothing at the moment it is needed. Every useless line dilutes the ones that matter.

## When to apply
Any text written for an agent: rules, skills, commands, instruction files, prompts. Documentation written
for people follows its own conventions.
<!-- /ai-core:ai-write-agent-instructions -->

## In this project
No project-specific notes.
