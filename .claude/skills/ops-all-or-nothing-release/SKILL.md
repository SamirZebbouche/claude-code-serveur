---
name: ops-all-or-nothing-release
description: "Use when designing a release pipeline — release on tags only, build every target before publishing any, handle signing secrets ephemerally."
---

<!-- ai-core:ops-all-or-nothing-release@v1 -->
## Rule
- **Release only on a version tag**; a merge alone ships nothing.
- **Build every target before publishing any**: a release is never half shipped.
- **Signing secrets are ephemeral**: decode the keystore or certificate into a temporary location and delete
  it in a `finally` (or equivalent), whatever the outcome.
- For licensed or heavy toolchains, a dedicated (self-hosted) runner that **keeps its import cache** between
  runs.

## Why
A partial release leaves users on different versions across platforms and makes rollback ambiguous. A
signing key left on disk after a failed job is a leak waiting to happen.

## When to apply
Any pipeline that publishes to several platforms or stores.
<!-- /ai-core:ops-all-or-nothing-release -->

## In this project
No project-specific notes.
