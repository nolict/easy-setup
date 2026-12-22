---
name: easy-setup
description: "Build or repair the foundation of a software project from scratch or in an existing repository. Covers requirements, stack analysis, architecture selection, docs-first planning, project structure, AGENTS.md, rules, reusable skills, README, ADRs, Diátaxis documentation, dev environment, and real verification. Use when starting a new project, introducing agent configuration into an existing repo, or fixing weak foundations without breaking current implementation."
metadata:
  version: "1.0.0"
---

# easy-setup

Build a project foundation from scratch, or repair the foundation of an existing project without breaking what works. The result is a clean structure, right-sized documentation, efficient agent configuration, a reproducible dev environment, and real verification evidence.

## Core rules

- **Language:** reply and write project documentation in the language of the user's request (e.g. Indonesian or English). Keep code, identifiers, paths, and commands unchanged.
- **Docs first:** before scaffolding code or changing structure, draft the foundation plan and key docs (requirements, architecture, ADR, verification plan). Show them to the user, then implement.
- **Existing project wins:** existing conventions and implementations outrank this skill. Never refactor, reformat, or delete unrelated code.
- **Inspect before writing:** read every target file first. If a file exists, show a proposed diff or snippet and get confirmation before changing it. Never overwrite silently.
- **Never fabricate:** every test, build, lint, or verification claim must come from a command actually run. If something could not be verified, say so and why.
- **Only what is needed:** no documentation, layers, abstractions, dependencies, or config without a real need. KISS, YAGNI, and the repo's existing conventions win over completeness templates.
- **Official docs, matching versions:** verify installed versions from manifests/lockfiles and read the matching official docs. Never guess CLI flags or APIs.
- **Ask only what matters:** take answers from the repo and request first. Ask only when an answer is unavailable and changes stack, architecture, or scope; include a recommended default.
- **No automatic commit or push:** commit or push only after explicit user approval.

## Workflow

Follow the phases in order. Phases 0-3 are read-only planning. Phase 4 writes the docs-first plan; wait for confirmation before Phase 5 unless the user explicitly authorized autonomous execution.

### Phase 0 - Detect project state
Classify the workspace: empty/new, existing without agent config, existing with agent config, or monorepo. Gather evidence from manifests, lockfiles, CI, docs, existing agent config (`AGENTS.md`, `CLAUDE.md`, `.agents/`, `.omp/`, `.opencode/`, `.claude/`, `.cursorrules`, `.github/copilot-instructions.md`), and git status.
New project: follow the main path. Existing project: read `references/existing-projects.md` first.
Output: short state summary + relevant existing files.

### Phase 1 - Understand the needs
Derive goals, users, core features, non-goals, constraints, and success criteria from the request and the repo. Ask only blocking questions, with recommended defaults. State assumptions explicitly.
Output: requirements summary + assumptions + open questions.

### Phase 2 - Analyze stack and constraints
Identify stack, runtime/dependency versions, package manager, test runner, CI, and deploy target from manifests/lockfiles (not memory). For existing projects keep the current stack unless the user asks to migrate. Note security, privacy/compliance, license, platform, and performance constraints. Read version-matched official docs (`references/stack-analysis.md`).
Output: `Component | Version | Evidence` table + constraints.

### Phase 3 - Choose the architecture
Pick the simplest architecture that meets current needs. Apply clean/modular boundaries, dependency direction, pure core + thin edges, security by design, and a test strategy. Do not add microservices, queues, caches, or extra layers without a measured reason. Record hard-to-reverse decisions as ADRs (`references/architecture.md`).
Output: architecture summary + ADR(s) when needed.

### Phase 4 - Docs-first foundation plan
Before writing code or scaffolding, create the initial docs and plan in the target project:

1. `README.md` draft: purpose, prerequisites, planned run/test commands, short structure, doc links.
2. A short architecture/design doc and ADR(s) for hard-to-reverse choices.
3. A concise implementation and verification plan: what will be created/changed, what is out of scope, and which real commands will prove it works.
4. Doc and agent-config plan mapped to Diátaxis and real needs (no placeholder pages).

Show the plan and docs to the user. Wait for confirmation before Phase 5 when the work creates a new project or changes existing structure/config. If the user explicitly authorized autonomous execution, continue after writing the plan docs and state assumptions. Use `references/documentation.md`.

### Phase 5 - Prepare the project structure
New/empty directory: scaffold with the framework's official CLI (check `--help` first), verify the scaffolded files exist. Never run a scaffolder in a non-empty project folder.
Existing project: keep the structure; fill only real gaps.
Create only directories/files used by the architecture; include `.gitignore`, `.env.example`, and real manifest scripts. No empty folders or placeholders.

### Phase 6 - Agent config and dev environment
- Write a concise `AGENTS.md` entry point (target <= 12 KiB): overview, real commands, MUST/NEVER constraints, Definition of Done, indices linking rules/skills/docs. Details go in linked files, not inline (progressive disclosure).
- Add only relevant rules and reusable skills. Existing agent config: reconcile, never overwrite; show diffs (`references/agent-config.md`).
- Finish the docs using Diátaxis: only the types the project needs. Keep docs short and current.
- Make the environment reproducible: lockfile, tool versions if relevant, scripts (`dev`, `test`, `lint`, `typecheck`, `build`), linter/formatter/typechecker/test runner that are actually used. CI/quality gates only if the repo already has them or the user asks.
- Secrets never in the repo; `.env` ignored, `.env.example` uses placeholders.

### Phase 7 - Testing and validation
Run the real commands after the last change: lint, typecheck, tests, build, and an app smoke run where applicable. Add unit tests for new core logic; no empty tests for coverage. Report commands, exit codes, and actual results. Fix failures caused by the changes; report pre-existing failures without silently fixing them (`references/quality-security.md`).

## Stop and ask before

- Changing or overwriting existing files/config not created by you.
- Destructive or irreversible actions (deleting data, reset, DB migration, force push) or global installs.
- Proceeding when requirements contradict each other or an architecture choice has major cost.

Otherwise choose the conservative default, record the assumption, and continue.

## Definition of Done

1. Requirements, assumptions, and non-goals are documented.
2. Stack and versions are verified from manifests/lockfiles.
3. Docs-first plan and ADRs exist for the decisions made.
4. Structure matches the chosen architecture without speculative abstractions.
5. `AGENTS.md` + relevant rules/skills exist, use real commands, and did not overwrite existing config.
6. Docs follow Diátaxis and stay within what the project needs.
7. Environment is reproducible (lockfile, scripts, `.env.example`).
8. Verification commands were run after the last change and their real results are reported.

## References

Load only what the active phase needs:
- `references/workflow.md` - detailed phase steps, question format, final report format.
- `references/stack-analysis.md` - stack detection, version matching, dependency policy.
- `references/architecture.md` - architecture selection, SOLID/DRY/KISS/YAGNI, scalability.
- `references/documentation.md` - docs-first plan, Diátaxis, README, ADR, writing style.
- `references/agent-config.md` - AGENTS.md, rules, skills, progressive disclosure, OMP.
- `references/quality-security.md` - security by design, testing, QA, evidence.
- `references/existing-projects.md` - safe audit and adoption for existing repos.
- Templates: `assets/AGENTS.md.template`, `assets/ADR.template.md`, `assets/README.template.md`, `assets/SKILL.template.md`.
