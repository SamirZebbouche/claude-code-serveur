---
name: sec-no-third-party-names-in-history
description: "Use when writing anything that will be pushed (files, file names, branch names, commit messages, pull request or issue text), above all in a public repository — keep third parties' names out and check before each push."
---

<!-- ai-core:sec-no-third-party-names-in-history@v1 -->
## Rule
Nothing that leaves the machine names a **third party**: a client, a prospect, the company an exercise or
an interview is for, a colleague, a person met on the job.
- This covers every pushed artefact: file contents, **file and folder names**, branch names, commit
  messages, pull request and issue text, generated reports published by CI.
- Private material that names them (briefs, interview notes, contracts) stays outside the history: outside
  the clone, or ignored before its first commit. An ignore pattern that contains the name leaks it too:
  ignore a neutral folder instead.
- **Before each push**, run a deterministic check of everything about to leave (the diff, the commit
  messages, the branch name) against a denylist kept outside the repository. A finding stops the push.
- Write about third parties generically ("the client", "the recipient company"), even in an internal note.
- A name that was pushed is reported to the human at once; while history is still rewritable, it is
  rewritten under the human's decision; once a protected branch holds it, it stays, and removing it from the
  files does not remove it from the history.

## Why
History is the part of a repository that nobody rereads and everybody can read: a name removed from the
files stays in a commit message, and on a protected main line it stays for good. A public repository makes
it searchable within hours. Only a check run before the push can prevent it; after the push, the damage
can only be limited.

## When to apply
Every repository that is pushed anywhere, with full strictness for a public one or one shared beyond its
owner. A local-only scratch repository needs none of it.
<!-- /ai-core:sec-no-third-party-names-in-history -->

## In this project
Avant chaque push, lancer `scripts/check-no-personal.ps1` avec la liste `DENYLIST.txt`, en plus de toutes les vérifications de cette pratique : contenu des fichiers, noms de fichiers, messages de commit, nom de la branche et texte des PR.
