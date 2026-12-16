---
name: ops-windows-scripting-pitfalls
description: "Use when writing or generating PowerShell or shell scripts on Windows, especially through an agent — native tools and stderr, backslashes in generated content, first end-to-end run."
---

<!-- ai-core:ops-windows-scripting-pitfalls@v1 -->
## Rule
- In **Windows PowerShell 5.1**, do not set `$ErrorActionPreference = 'Stop'` around native tools (git,
  python, package managers, 3D or build tools): any line they write to stderr, even an info log, becomes a
  terminating error. Keep `Continue` and check `$LASTEXITCODE` after each native call.
- When an agent writes content containing **backslashes** (regular expressions, Windows paths) through a
  shell heredoc, doubled backslashes can be collapsed silently. Write such content with a file-writing tool
  (or build backslashes programmatically), then check the bytes on disk.
- **Run every new script end to end once** before calling it done; a script that only ran in pieces has not
  run.

## Why
These failures look like crashes of the tool or vacuous successes (a corrupted regex that matches nothing
prints green). They are easy to misdiagnose and cheap to prevent.

## When to apply
Scripts targeting Windows, and any content an agent writes through a shell on Windows.
<!-- /ai-core:ops-windows-scripting-pitfalls -->

## In this project
No project-specific notes.
