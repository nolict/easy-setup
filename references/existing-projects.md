# Existing projects: audit and safe adoption

Goal: improve foundations without breaking existing implementation. Existing conventions and behavior win over this skill.

## Read-only audit

1. Git state: `git status --short`, current branch, recent commits. If the user has uncommitted changes, do not reset/stash/overwrite them; work around them.
2. Stack: manifests, lockfiles, versions, package manager, CI, deploy hints (see `references/stack-analysis.md`).
3. Conventions: existing folder structure, naming, lint/format/typecheck/test config, `CONTRIBUTING*`, docs.
4. Existing agent config: `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.cursorrules`, `.cursor/`, `.github/copilot-instructions.md`, `.agents/`, `.omp/`, `.opencode/`, `.claude/`.
5. Gaps against the foundation checklist:
   - Docs-first understanding of the project (README, architecture/design, ADR).
   - `AGENTS.md` with real commands and constraints.
   - Dev environment scripts, lockfile, `.env.example`, `.gitignore`.
   - Tests and quality checks.
   - Rules/skills only where genuinely useful.
6. Risks: failing tests/build, undocumented behavior, security issues. Report findings; do not silently expand scope.

## Rules

- Follow existing conventions and architecture; do not rewrite or migrate them.
- No unrelated refactoring, reformatting, dependency upgrades, or renames.
- Preserve public APIs and behavior unless the user asks to change them.
- Never run scaffolders in a non-empty project.
- Never delete competing or legacy agent configs; reconcile or ask.
- Prefer minimal additions that fill real gaps over regenerating whole trees.

## Safe change procedure

1. Read the complete target file before editing.
2. If the file exists: prepare the smallest change; show the diff or snippet; ask before changing config/docs existing files unless the user already authorized edits to them.
3. Apply minimal edits; preserve unrelated sections and formatting.
4. Verify with real commands and report results.

## Gap handling

| Gap | Action |
|-----|--------|
| Missing README | Add concise README from observed facts; verify commands exist |
| Existing README/docs | Improve only inaccurate/missing parts; propose diff |
| Missing AGENTS.md | Add concise `AGENTS.md` from real manifest scripts |
| Existing AGENTS.md | Propose an added section/diff; do not overwrite |
| Missing ADR | Add ADR only for a real hard-to-reverse decision made/needed now |
| Missing scripts/tests | Add only what can be verified and is in scope; report missing tooling |
| Conflicting agent config/commands | Stop, report conflict, ask for the source of truth |

## Monorepos

- A root `AGENTS.md` (shared overview, workspace commands) plus package-level `AGENTS.md` only when package commands/conventions differ.
- Scope findings per package; do not apply one package's stack to another.
- Check workspace boundaries and shared dependency rules.

## Output

```text
State: <new/existing/monorepo + key facts>
Existing files respected: <list>
Gaps found: <list>
Proposed changes: <list + diff/snippet references>
Verification: <commands + real results>
Risks / pre-existing failures: <list>
```
