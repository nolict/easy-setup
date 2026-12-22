<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/nolict/easy-setup/main/docs/images/banner-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/nolict/easy-setup/main/docs/images/banner-light.svg">
    <img src="https://raw.githubusercontent.com/nolict/easy-setup/main/docs/images/banner-light.svg" alt="easy-setup" width="100%" />
  </picture>
</p>

<p align="center">
  <code>curl -fsSL https://raw.githubusercontent.com/nolict/easy-setup/main/install.sh | bash</code>
</p>

<p align="center">
  <a href="#install">Install</a> · <a href="#supported-clis">Supported CLIs</a> · <a href="#benchmark">Benchmark</a> · <a href="#what-is-included">What's included</a> · <a href="README.id.md">Bahasa Indonesia</a>
</p>

---

**An AI Agent Skill that builds or repairs the foundation of a software project, with docs first and verification that is actually run.**

`easy-setup` works with new and existing repositories. When invoked, the agent inspects the workspace, understands requirements and constraints, picks a right-sized architecture, writes the foundation plan and key documents first, then sets up structure, agent configuration, development environment, and runs real checks.

Works with OMP, OpenCode, Claude Code, Codex CLI, Cursor, Gemini CLI, and GitHub Copilot CLI.

## Why easy-setup

- **Docs first.** The agent drafts the README, architecture notes, ADRs, and implementation/verification plan before scaffolding or restructuring. You see the plan before code is written.
- **Safe on existing projects.** Existing conventions win. The skill audits first, maps gaps, shows a diff or snippet, and never overwrites files or configs without approval.
- **Small context footprint.** Progressive disclosure: only a concise `SKILL.md` loads at activation, and reference files load for the phase in use.
- **Right-sized, not template-heavy.** No forced wiki, no placeholder pages, no speculative abstractions. Docs follow Diátaxis and only what the project needs is created.
- **Evidence over claims.** Every test, build, or lint result comes from a command actually executed. Unverified items are reported as unverified.
- **Version-matched guidance.** Stack and dependency versions come from manifests and lockfiles, and official documentation for those versions is used instead of memory.
- **Language adaptive.** The skill replies and writes project docs in the language of the user's request, while keeping code, paths, and identifiers unchanged. This README is available in [English](README.md) and [Bahasa Indonesia](README.id.md).

## How it works

![Workflow without and with easy-setup](docs/images/workflow.svg)

1. **Detect project state:** empty, existing, partial config, or monorepo.
2. **Understand the needs:** goals, users, core features, non-goals, constraints, success criteria.
3. **Analyze stack and constraints:** versions from manifests and lockfiles, version-matched official docs.
4. **Choose architecture:** simplest shape that fits, clean/modular boundaries, security by design.
5. **Docs-first plan:** README draft, architecture doc, ADRs, implementation and verification plan.
6. **Prepare structure:** official framework scaffolder for new projects; minimal gap filling for existing ones.
7. **Agent config and environment:** concise `AGENTS.md`, relevant rules and skills, scripts, lockfile, `.env.example`.
8. **Test and validate:** run real lint, typecheck, test, build, and smoke checks; report actual results.

## Benchmark

![Context footprint benchmark](docs/images/benchmark.svg)

Static measurement against [RedLucky/agent-initiator](https://github.com/RedLucky/agent-initiator) (main branch, measured 2026-12-22). Token estimates use `bytes / 4`; this is a static file measurement, not an A/B model run.

| Metric | agent-initiator | easy-setup |
|--------|-----------------|------------|
| Loaded before first task | 25.6 KB, about 6.4k tokens (`AGENTS.md` 12.1 KB + 7 always rules 13.5 KB) | 8.5 KB, about 2.1k tokens (`SKILL.md`) |
| Discovery metadata | Per-repo files, no global skill metadata | 465-character description, about 0.1k tokens |
| References loaded on demand | Scoped rules (1.4 to 2.9 KB) and 8 skills (11.6 KB) | 7 references loaded per phase (for example 17 KB for docs phase, 21 KB for agent config phase) |
| Fixed template files written per repository | 32 base files (14 rules, 8 skills, 8 `.claude` mirrors, `AGENTS.md`, `CLAUDE.md`), before framework presets and wiki | 0 fixed template files; docs-first files are project-specific, and rules/skills are added only when needed |
| Documentation | Bilingual wiki (16 English + 16 Indonesian pages, 185 KB in the reference repo) | Diátaxis pages as needed; no mandatory wiki |

What the comparison shows:

- **Context:** easy-setup loads roughly one third of the always-on context before work starts. Reference files are only read for the active phase.
- **Over-context:** easy-setup does not mirror files across agent directories or force documentation pages that no one reads.
- **Scope:** agent-initiator still has a larger preset catalog (23 stack presets) and mirrors skills for Claude Code. easy-setup instead detects and configures the CLIs you select, and adapts to any stack through official scaffolders and version-matched docs.
- **Natural output:** easy-setup has no mandatory tool jargon, no required generated wiki, and no placeholder skeletons. Docs are written only where they serve a reader.

## Supported CLIs

The installer auto-detects installed CLIs (binary or existing config directory) and copies the skill to the user-level skill directory for each selected CLI.

| CLI | Detected by | Installed to |
|-----|-------------|--------------|
| OMP | `omp` or `~/.omp` | `~/.omp/agent/skills/easy-setup` |
| OpenCode | `opencode` or `~/.config/opencode` | `~/.config/opencode/skills/easy-setup` |
| Claude Code | `claude` or `~/.claude` | `~/.claude/skills/easy-setup` |
| Codex CLI | `codex`, `~/.codex`, or `~/.agents` | `~/.agents/skills/easy-setup` |
| Cursor | `cursor`, `cursor-agent`, or `~/.cursor` | `~/.cursor/skills/easy-setup` |
| Gemini CLI | `gemini` or `~/.gemini` | `~/.gemini/skills/easy-setup` |
| GitHub Copilot CLI | `copilot` or `~/.copilot` | `~/.copilot/skills/easy-setup` |

Notes:

- OMP also reads project skills from `.omp/skills`, `.agents/skills`, `.claude/skills`, and `.opencode/skills`. The installer installs the user-level skill in `~/.omp/agent/skills`.
- If OMP's `~/.omp/agent/config.yml` has a `skills.includeSkills` allowlist that does not include `easy-setup`, the installer adds `- easy-setup` to it. It does not modify other keys.
- Codex CLI reads user skills from `~/.agents/skills`. Cursor and Gemini CLI read project `.agents/skills` as a compatibility alias; their user-level paths are installed above.
- The installer never overwrites an existing `easy-setup` directory unless its `SKILL.md` declares `name: easy-setup`.

## Install

### Quick install (curl)

```bash
curl -fsSL https://raw.githubusercontent.com/nolict/easy-setup/main/install.sh | bash
```

The installer detects supported CLIs on your machine and opens an interactive selector:

```text
  Select target CLIs  space toggle · enter confirm · a all · q cancel

  > [ ] OMP                  installed · binary: omp, config: ~/.omp
    [ ] OpenCode             not installed · binary: opencode, config: ~/.config/opencode
    [ ] Claude Code          not installed · config: ~/.claude
    [ ] Codex CLI            not installed · not detected
    [ ] Cursor               not installed · not detected
    [ ] Gemini CLI           not installed · not detected
    [ ] GitHub Copilot CLI   not installed · not detected
```

The selector lists every supported CLI. Each row shows whether `easy-setup` is already `installed` (green) or `not installed`, followed by detection info (`binary`, `config`, or `not detected`). Use `↑`/`↓` to move, `Space` to toggle, `A` to select or clear all, and `Enter` to install. Selection is read from `/dev/tty`, so it works when the script is piped through `bash`. Selecting an installed CLI updates it in place.

### Non-interactive install

```bash
# All detected CLIs
curl -fsSL https://raw.githubusercontent.com/nolict/easy-setup/main/install.sh | bash -s -- --all

# Specific CLIs
curl -fsSL https://raw.githubusercontent.com/nolict/easy-setup/main/install.sh | bash -s -- --cli omp,opencode

# Preview without writing
curl -fsSL https://raw.githubusercontent.com/nolict/easy-setup/main/install.sh | bash -s -- --dry-run --all

# List supported CLIs, detection status, and destinations
curl -fsSL https://raw.githubusercontent.com/nolict/easy-setup/main/install.sh | bash -s -- --list

# Uninstall from selected CLIs
curl -fsSL https://raw.githubusercontent.com/nolict/easy-setup/main/install.sh | bash -s -- --uninstall --cli omp
```

### From a clone

```bash
git clone https://github.com/nolict/easy-setup.git
cd easy-setup
./install.sh
```

### Installer options

| Option | Description |
|--------|-------------|
| `--all` | Install for every detected CLI, non-interactive |
| `--cli <ids>` | Comma-separated target list: `omp`, `opencode`, `claude`, `codex`, `cursor`, `gemini`, `copilot` |
| `--dry-run`, `-n` | Show what would change without writing files |
| `--uninstall` | Remove the skill from selected CLIs (only if it is `easy-setup`) |
| `--list` | Show all supported CLIs with detection status, install status, and destinations |
| `--no-color` | Disable colored output |
| `-v`, `--version` | Print installer version |
| `-h`, `--help` | Show help |

### Why curl and not npx

`easy-setup` installs plain markdown skill files. A shell installer has no Node.js or package manager dependency, works on any machine with `bash`, `curl`, and `tar`, and can target seven different CLIs in one run. An npm package would add a runtime requirement and a second distribution path for no functional gain.

## Usage

Start a new session in your CLI after installation, then ask the agent to set up or repair a project. The skill is discovered from its description; in OMP you can also invoke it explicitly with `/skill:easy-setup`.

**New project**

```text
Use easy-setup to create a new project for a small invoicing API.
Stack: TypeScript, Fastify, PostgreSQL. Include docs first.
```

**Existing project**

```text
Use easy-setup on this repository. Audit the current structure, identify
missing foundations, and propose changes without breaking existing behavior.
```

**Targeted repair**

```text
Use easy-setup to repair the agent configuration and documentation in this repo.
Do not refactor the application code.
```

Expected behavior:

- New or structural work: the agent writes a docs-first plan, then waits for confirmation unless you explicitly allowed autonomous execution.
- Existing projects: read-only audit first, gap list, proposed diffs, minimal edits, then verification.
- Final report: what changed, commands run with real results, what was not verified and why, assumptions, and follow-ups.

## What is included

```text
easy-setup/
├── SKILL.md                      # Entry point (progressive disclosure)
├── references/
│   ├── workflow.md               # Detailed phases, question and report formats
│   ├── stack-analysis.md         # Versions, version-matched official docs, dependency policy
│   ├── architecture.md           # Right-sized architecture, SOLID/DRY/KISS/YAGNI, scalability
│   ├── documentation.md          # Docs-first gate, Diátaxis, README, ADRs, writing style
│   ├── agent-config.md           # AGENTS.md, rules, skills, progressive disclosure, OMP specifics
│   ├── quality-security.md       # Security by design, testing, QA, evidence
│   └── existing-projects.md      # Read-only audit, safe adoption, gap handling, monorepos
└── assets/
    ├── AGENTS.md.template
    ├── ADR.template.md
    ├── README.template.md
    └── SKILL.template.md
```

`SKILL.md` stays concise (about 100 lines, 8.5 KB). Detailed material lives in references that load only when the active phase needs them.

## Skill design

- **Agent Skills format:** valid `name` and `description` frontmatter, matching directory name, references one level deep.
- **Docs-first gate:** Phase 4 produces README, architecture/design, ADRs, and a verification plan before structural changes.
- **Safety rules:** existing project conventions win; inspect before writing; no silent overwrite; stop for destructive actions.
- **Verification rules:** no fabricated test results; failures caused by the change are fixed; pre-existing failures are reported.
- **Stop conditions:** ambiguous requirements, overwriting existing config, destructive or irreversible operations, and major architecture tradeoffs.
- **Definition of Done:** requirements, verified stack, docs-first plan, right-sized structure, agent config without overwriting, Diátaxis docs, reproducible environment, and real verification evidence.

## Repository checks

For changes to the skill or installer:

```bash
# Syntax check installer, frontmatter, and referenced files
./scripts/validate.sh

# Preview installer behavior against the local checkout
./install.sh --list
./install.sh --dry-run --all
```

## Contributing

Issues and pull requests are welcome. Keep the skill concise: add detail to a reference file instead of `SKILL.md`, and keep instructions and documentation in English so the skill stays portable, while runtime output follows each user's request language. Use conventional commit messages.

## Credits

Inspired by [RedLucky/agent-initiator](https://github.com/RedLucky/agent-initiator). The Agent Skills format is an open standard from [agentskills.io](https://agentskills.io).
