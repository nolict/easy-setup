# Detailed workflow

Companion to the phases in `SKILL.md`. Read only the section for the active phase.

## Operating modes

| Request looks like | Mode | Path |
|--------------------|------|------|
| "Create a new ... app", empty directory | New project | Phases 0-7 |
| "Add agent setup / fix foundations" in a populated repo | Existing project | Follow `references/existing-projects.md` first, then Phases 1-7 as gaps require |
| "Repair docs / agent config / structure" in a repo | Targeted repair | Audit the gap, propose docs-first plan, minimal edit, verify |

## Phase 0 - Detect state

Collect evidence without modifying files:

- Workspace root and git state: `git status --short`, `git log -5 --oneline` when it is a git repo.
- Manifests and lockfiles:
  - Node/JS/TS: `package.json`, `pnpm-lock.yaml`, `package-lock.json`, `yarn.lock`, `bun.lock*`, `tsconfig.json`.
  - Python: `pyproject.toml`, `requirements*.txt`, `uv.lock`, `poetry.lock`, `Pipfile`.
  - Go/Rust/Java/PHP/Ruby: `go.mod`, `Cargo.toml`, `pom.xml`/`build.gradle*`, `composer.json`, `Gemfile`.
- Monorepo markers: `pnpm-workspace.yaml`, `workspaces` field, `turbo.json`, `nx.json`, `.moon/workspace.yml`, `lerna.json`.
- Agent and editor config: `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.agents/`, `.omp/`, `.opencode/`, `.claude/`, `.cursorrules`, `.cursor/`, `.github/copilot-instructions.md`.
- Docs and quality setup: `README*`, `docs/`, `CONTRIBUTING*`, `.editorconfig`, lint/format/typecheck/test config, `.github/workflows/`, `.gitlab-ci.yml`.

Classify:

| State | Path |
|-------|------|
| Empty folder or no project files | New project |
| Existing project, no agent config/docs | Existing project: fill foundations incrementally |
| Existing project, partial agent config/docs | Reconcile: keep existing, fill gaps |
| Monorepo | Root plus affected packages; never apply one package context to all |

Output: 3-8 line state summary + list of existing files to respect.

## Phase 1 - Requirements

Write down:

- Goal and users.
- Core features that must exist.
- Non-goals (explicitly out of scope).
- Constraints: time, platform, deployment, security/privacy, compatibility.
- Verifiable success criteria.

Ask a question only when all are true: the answer is not in the repo or request, and the answer changes stack, architecture, or scope materially. Use one compact block:

```text
I need to confirm:
1. <question> - recommended: <default>
```

Record assumptions for everything else. Do not write code or docs before the scope and non-goals are clear.

## Phase 2 - Stack and constraints

See `references/stack-analysis.md`. Output table `Component | Version | Evidence` and a short constraint list.

## Phase 3 - Architecture

See `references/architecture.md`. Output: component/module summary, responsibilities, dependency direction, data flow, and ADR(s) for decisions that are expensive to reverse.

## Phase 4 - Docs-first plan

This gate exists so the written design matches what the user asked for before structure is created. Produce in the target project (or as a draft when no project directory exists yet):

1. `README.md` draft - purpose, prerequisites, planned commands, short structure, doc links.
2. Architecture/design doc (`docs/explanation/architecture.md` or a single `docs/architecture.md` for small projects).
3. ADR(s) in `docs/adr/NNNN-<kebab-title>.md` using `assets/ADR.template.md`.
4. Implementation and verification plan - files to create/change, out of scope, real commands that will verify the result.
5. Documentation and agent-config plan - which Diátaxis docs and which rules/skills are actually needed.

Present the plan and docs to the user. If the user explicitly authorized autonomous execution, continue after writing them and state assumptions; otherwise wait for confirmation before Phase 5.

## Phase 5 - Project structure

- New/empty directory: use the official framework scaffolder. Run `<cli> --help` or check docs for the installed version first. Verify expected files exist; some scaffolders exit 0 on failure. If the scaffolder fails, report the command and output; do not pretend it worked.
- Never run a scaffolder inside a non-empty project folder.
- Add only structure required by the architecture: `.gitignore`, `.env.example`, manifest scripts, source folders per module.
- No empty folders, placeholder files, or speculative abstractions.

## Phase 6 - Agent config and environment

See `references/agent-config.md` and `references/documentation.md`.

- `AGENTS.md` concise entry point; real commands only.
- Rules/skills only for real stack needs; reconcile existing files.
- Finish docs per Diátaxis; update the README draft with real commands.
- Lockfile consistent with the package manager; scripts for dev/test/lint/typecheck/build where applicable.
- `.env.example` placeholders; `.env` ignored; no secrets.
- Install/provision only tools that are actually used; verify availability before running.

## Phase 7 - Testing and validation

Run real commands after the last edit:

```bash
<install only if needed>
<lint>
<typecheck>
<test>
<build>
<smoke run, if the project has a runnable surface>
```

- Add unit tests for new core logic and edge cases; never empty tests purely for coverage.
- Report exact commands, exit codes, pass/fail counts, and errors.
- Fix failures caused by your changes; report pre-existing failures without silently fixing unrelated code.
- If a command cannot run (tool missing, no test script), say so and why.

## Final report format

```text
Summary: <what was built or repaired>
Created: <files>
Changed: <files + reason>
Verification:
  - `<command>` -> <exit code, real result>
  - `<command>` -> <exit code, real result>
Not verified: <items + reason>
Assumptions: <list>
Follow-ups: <list, if any>
```
