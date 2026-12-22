# Agent configuration

Goal: give the agent enough context at small context cost, with no duplication.

## Progressive disclosure

Three levels:

1. **Metadata** - skill `name` + `description`, loaded during discovery.
2. **Instructions** - `AGENTS.md` (project entry point) or `SKILL.md`; loaded when relevant.
3. **Resources** - rules, references, assets; read only when directed.

Practical rules:

- Keep `AGENTS.md` concise: target <= 12 KiB (some tools hard-cap at 32 KiB). Put details in linked files, not inline.
- One fact lives in one place; link instead of copying.
- Skill references stay one level deep from `SKILL.md`; keep each reference focused.

## AGENTS.md

Include:

- Short project overview and repo map (important paths).
- Real commands from the manifest: install, dev, test, lint, typecheck, build. If a script does not exist, say it is missing; never invent commands.
- Project-specific conventions and MUST/NEVER constraints.
- Definition of Done.
- Index of rules and skills (name + when to read).
- Links to key docs.

Template: `assets/AGENTS.md.template`.

## Rules

Create a separate rule only when the guidance is long or applies to a subset of files.

- Compatible frontmatter: `description`, `globs` (file patterns), `alwaysApply` (true/false).
- Keep rules checkable and short; add concrete examples only when useful.
- Common categories when relevant: code quality, naming, error handling/logging, security, testing, architecture, documentation, git workflow, dependencies, language/framework specifics.
- Do not create rules for stacks this project does not use.

## Reusable skills

Use the Agent Skills format:

```text
<project>/.omp/skills/<name>/SKILL.md      # native OMP project skills
<project>/.agents/skills/<name>/SKILL.md   # cross-agent compatibility
```

- `name`: lowercase-hyphen, 1-64 chars, matches the folder name.
- `description`: <= 1024 chars; state what it does and when to use it.
- Body < 500 lines; details in `references/` one level deep.
- Create skills for repeated procedures (e.g. add endpoint/module, release, write ADR). Do not create a skill for a one-off task.
- Template: `assets/SKILL.template.md`.

## CLI skill locations

Global (user-level) skill directories for the common CLI agents:

| CLI | Global directory |
|-----|------------------|
| OMP | `~/.omp/agent/skills/<name>/SKILL.md` |
| OpenCode | `~/.config/opencode/skills/<name>/SKILL.md` |
| Claude Code | `~/.claude/skills/<name>/SKILL.md` |
| Codex CLI | `~/.agents/skills/<name>/SKILL.md` |
| Cursor | `~/.cursor/skills/<name>/SKILL.md` (also reads `~/.agents/skills`) |
| Gemini CLI | `~/.gemini/skills/<name>/SKILL.md` (also reads `~/.agents/skills`) |
| GitHub Copilot CLI | `~/.copilot/skills/<name>/SKILL.md` |

Project-level skills typically live in `.omp/skills/`, `.agents/skills/`, `.claude/skills/`, `.opencode/skills/`, `.cursor/skills/`, or `.gemini/skills/` depending on the CLI.

Discovery rules that apply across these CLIs:

- Discovery is non-recursive: one directory level under `skills/` containing `SKILL.md`.
- `name` + `description` frontmatter is required for reliable discovery; a meaningful description drives matching.
- Supporting files are resolved relative to the skill directory.
- OMP does not read `~/.config/opencode/skills` as a global source; OpenCode does not read `~/.omp/agent/skills`.
- Optional OMP metadata: `hide: true` / `disableModelInvocation: true` to keep a skill manual-only; `enabled: false` to skip it. Do not set these unless needed.

## Existing agent config

Inspect before writing: `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.cursorrules`, `.cursor/rules/`, `.github/copilot-instructions.md`, `.agents/`, `.omp/`, `.opencode/`, `.claude/`.

- Read them first; understand established conventions and commands.
- Do not overwrite or delete. Propose additions as a diff or snippet.
- If there are conflicts (different commands, contradictory rules), report and ask for a decision.
- Do not mirror config across tools unless those tools are actually used. Add an adapter only when needed (e.g. `CLAUDE.md` containing `@AGENTS.md` for Claude Code).

## Checklist

- [ ] Concise `AGENTS.md` with real commands, constraints, DoD, and links.
- [ ] Only relevant rules/skills; valid frontmatter.
- [ ] No duplicated facts across files.
- [ ] Existing config untouched; changes proposed for approval.
