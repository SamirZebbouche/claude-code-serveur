---
name: ai-instructions-point-dont-copy
description: "Use when writing or editing agent instruction files or skills — inline stable rules, link volatile references, keep each rule self-contained."
---

<!-- ai-core:ai-instructions-point-dont-copy@v2 -->
## Rule
- **Inline the stable** (conventions, rules). **Point to the volatile** (glossary, decision records,
  specs, docs): a short entry that links the source of truth. Never copy it.
- For a directory of references (decision records, docs), point to the directory; do not pre-index it.
  The agent reads it when needed.
- Each rule is **self-contained**: it does not refer to another rule file by path. State the principle,
  or refer to a section by name.
- Each rule file **declares its scope** (the paths it governs) at the top and applies only there:
  throwaway code and production code may obey different rules. Where the agent supports path-scoped rules
  (e.g. a `paths:` frontmatter), use it so the rule loads only where it applies.
- Never add a rule you cannot justify.

## Why
Copied references drift and bloat every instruction file; inlining volatile content forces a re-sync at
every change. A link survives and the agent follows it on demand. Rules are installed and loaded
separately, so a path to another rule file is a dead link where the rule ends up. A rule without a declared scope
gets applied where it does harm, or crowds the context everywhere.

## When to apply
Any agent instruction file (`CLAUDE.md`, `AGENTS.md`, `GEMINI.md`, Copilot instructions) or skill.
<!-- /ai-core:ai-instructions-point-dont-copy -->

## In this project
No project-specific notes.
