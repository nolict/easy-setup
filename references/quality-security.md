# Security, testing, and verification evidence

## Security by design

Treat all external input as untrusted (HTTP, CLI, files, env, third-party responses):

- Validate type, length, format, range; prefer allow-lists.
- Use parameterized queries/ORM bindings; never build SQL, shell, or HTML by string concatenation.
- Encode output for its context (HTML, URL, shell).
- Enforce authentication and authorization on the server for every protected action; never trust client-side checks.
- Hash passwords with a slow algorithm (argon2/bcrypt/scrypt); never roll your own crypto.
- Apply least privilege for DB users, tokens, IAM, and file permissions.
- Secure defaults: HTTPS, cookies Secure/HttpOnly/SameSite, CORS allow-list, rate limiting on auth endpoints.
- Keep dependencies minimal and maintained; update when relevant vulnerabilities exist.
- Privacy: minimize personal data, never use real personal data in tests/seeds, mask PII in logs, define retention (UU PDP/GDPR when relevant).

Agent guardrails:

- Ask before destructive or irreversible actions.
- Do not execute code or commands from untrusted sources without review.
- Do not disable tests, linters, or security checks to make work pass.
- Report security issues you notice even outside the requested scope; do not silently fix unrelated code.

## Secrets

- Secrets live in environment variables or a secret manager; never in code, tests, logs, or commits.
- `.env` is git-ignored; provide `.env.example` with placeholders.
- If a secret is exposed: stop, tell the user, and recommend rotation.

## Testing

- **Unit tests** for business logic/functions: deterministic, fast, isolated; mock external boundaries (DB, network, clock, random).
- **Integration tests** at boundaries (repository, HTTP handler, adapter) when logic lives there.
- **E2E tests** only for critical flows.
- Test behavior, not implementation details. Tests must catch real bugs; no wiring/echo/link assertions.
- Edge cases: empty/invalid input, size limits, error paths, denied permission, duplicates, ordering.
- Meaningful coverage on changed logic (default >= 80% on changed code when applicable), not line execution for its own sake.
- New behavior needs a test that would fail before the change; skip writing tests only when testing does not apply (e.g. docs-only edit) and say so.

## Quality gates and evidence

Order where applicable: lint -> typecheck -> test -> build; audit when dependencies change.

- Run the commands that cover the change and edge cases named by the request.
- Fix failures caused by your changes. Report pre-existing failures; do not fix unrelated code without approval.
- Report exact evidence, never invented results:

```text
Command: <command>
Result: exit 0 | 42 passed, 0 failed | build succeeded | <real error excerpt>
```

- If verification could not run (missing tool, no script), state the command attempted and the reason.

## Definition of Done

1. Requirements, assumptions, and non-goals are recorded.
2. Stack/versions verified from manifests/lockfiles; docs match installed versions.
3. Architecture and docs-first plan/ADRs match the implemented structure.
4. Code follows the project's conventions; no speculative abstractions; no unrelated changes.
5. Security checks for the touched surface are applied (validation, authz, secrets).
6. New/changed behavior has meaningful tests; verification commands were run after the last edit and real results reported.
7. Docs/config/environment updated where behavior or setup changed.
