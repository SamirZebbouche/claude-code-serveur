---
name: docs-living-documentation
description: "Use when deciding whether and where to document something, or when a change alters a fact a document states — the code and tests are the documentation, nothing that needs manual syncing, documents kept true in the same change."
---

<!-- ai-core:docs-living-documentation@v2 -->
## Rule
- **Code and tests are the documentation**: expressive names, rich types and readable tests describe the
  behaviour; tests read as specifications.
- **No documentation that needs manual effort to stay in sync with the code.** Prefer generated or
  code-embedded documentation.
- **Structural decisions** go to decision records (context, decision, alternatives, consequences); feature
  notes and fix write-ups that are not structural decisions go elsewhere (design notes), not into the
  decision log.
- **A guided tour, not a copy**: the README and the architecture overview point readers to the code.
- **Types, attributes and names over comments** to convey intent.
- **A document describes the mechanism the code has.** When the code and a descriptive document disagree,
  the document is fixed, in the same change as the code.
- **A changed fact is searched everywhere**: when a change alters a name, a number, a command, a path or a
  rule, search every descriptive file for its other mentions (including files the change does not touch)
  and fix them in the same change.
- **Organise product documentation by feature, not by delivery**: no pull request numbers or batch names
  outside the roadmap; they go stale and mean nothing to a later reader.
- **A deferral announced in code, a comment or a description points to an item** that exists where the
  project tracks its work.

## Why
Prose that restates the code drifts the moment the code changes, and stale documentation is worse than
none: it is trusted and wrong. Documentation that lives in the code changes with it, by construction; what
remains in prose stays true only if each change that alters a fact also hunts down its other mentions.
Delivery logistics belong to the history and the roadmap; in the documentation they date it at once.

## When to apply
Every project. Public APIs and onboarding guides still deserve prose, kept short and pointing to the code.
<!-- /ai-core:docs-living-documentation -->

## In this project
No project-specific notes.
