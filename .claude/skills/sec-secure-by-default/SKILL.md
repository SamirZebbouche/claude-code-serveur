---
name: sec-secure-by-default
description: "Use when writing, reviewing or designing anything that handles input, identity, secrets, personal data, dependencies, containers or an AI model — hold every change to a security standard nobody had to ask for."
---

<!-- ai-core:sec-secure-by-default@v1 -->
## Rule
Security is part of the craft, like tests: it does not wait for a client to request it, and a control is
not optional because no requirement names it.

**Start from the threat.** Before choosing a control, say who could do what through which entry point
(STRIDE is enough). Write abuse cases beside the use cases, and give each control a test that tries to
defeat it. Default to least privilege, defence in depth, the smallest attack surface, and failing closed.

**Access**
- Authorisation is checked on the server, on every request and for every object: an identifier changed in a
  URL, a message or a payload never reaches someone else's data.
- Sessions use `HttpOnly`, `Secure` and `SameSite` cookies, expire, and rotate at login; state changes are
  protected against CSRF; a WebSocket authenticates at the handshake and checks its `Origin`.
- Passwords are hashed with a slow, salted algorithm (argon2, bcrypt) and never stored or logged in clear.

**What comes in, what goes out**
- Every outside input is untrusted: network, files, uploads, command-line arguments, transcribed speech,
  and the output of an AI model. Check type, size, format and range against an allowlist before use.
- Every size has a bound: body, upload, message, chunk, collection, duration.
- No query, shell command or file path built by string concatenation: parameterise, and check that a
  resolved path stays inside its root.
- Encode each output for where it lands: escaped HTML, CSV cells that cannot start a formula (`=`, `+`, `-`,
  `@`, tab, carriage return), no server-side fetch of a URL found in content, no unsafe deserialisation,
  no regular expression open to catastrophic backtracking.

**AI models**
- A prompt built from untrusted text can be hijacked: what the model returns never grants a right,
  validates a decision or triggers an action on its own; a person or a deterministic rule does.
- The model's output is validated against a schema and stays untrusted downstream.
- Loading weights can run code: prefer formats that cannot (safetensors), load with code execution off, and
  never enable remote code without reading it.
- The input and the time given to a model are bounded.

**Secrets and data**
- No secret in code, tests, images or image layers, logs, error messages or git history: pass it at run
  time, or as a build secret when only the build needs it. A leaked secret is rotated, not just removed.
- Keep only the data the purpose needs, for a stated duration; deleting it includes copies and backups.
- Personal or sensitive content stays out of logs, exceptions, telemetry, test fixtures, and prompts sent
  to an external service.
- Encrypt in transit, and at rest when the data warrants it, with standard cryptography and keys kept apart
  from the data.

**Supply chain and runtime**
- Dependencies are locked with hashes and audited for known vulnerabilities before they are added and before
  a release; images are pinned by digest for a delivery; the origin of every model's weights is known.
- Containers run as a non-root user, without extra capabilities or the container runtime's socket, with a
  read-only root filesystem where possible and resource limits.
- No outbound traffic that is not needed and declared; third-party telemetry is switched off, and the switch
  is proven with the network cut.
- Web responses carry security headers: a content security policy, `frame-ancestors`, strict CORS, and HSTS
  once served over HTTPS.

**Traceability and failure**
- Every change to sensitive data records who did what and when, append-only, without the content itself.
- Every external call has a timeout, every stream has backpressure, and backups are proven by a restore.
- A failure surfaces: it neither grants access nor loses data silently.
- Security rules run with the other static checks, and a dependency audit runs before each release.

**Deferring a control.** A missing control that the change does not make worse may wait, with a resolution
trigger (a milestone, an observable event) written where the project tracks its work; "later" is not one.
A flaw the change itself introduces is fixed in that change.

## Why
Nobody who orders software lists every precaution, any more than a client tells a builder to wear a helmet.
A control added after delivery costs far more than one built in, and the flaw lands on people who trusted
the tool. Writing a deferral down with its trigger keeps an accepted risk visible instead of forgotten.

## When to apply
Every change to code, configuration, containers or dependencies, and to the documents that describe them.
A throwaway spike still keeps the rules on secrets, personal data and outbound traffic; the rest applies
once its code is promoted.
<!-- /ai-core:sec-secure-by-default -->

## In this project
No project-specific notes.
