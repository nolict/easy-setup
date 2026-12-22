# AGENTS.md

Instructions for AI coding agents working in **easy-setup**.

## Project overview

- **Type:** reusable Agent Skill + shell installer
- **Purpose:** build or repair software project foundations from scratch or in existing repositories
- **Content language:** English (portable for public use); runtime responses and project docs follow the user's request language
- **Installer:** `install.sh` (bash, no Node.js dependency)
- **Supported CLIs:** OMP, OpenCode, Claude Code, Codex CLI, Cursor, Gemini CLI, GitHub Copilot CLI

## Repository map

| Path | Purpose |
|------|---------|
| `SKILL.md` | Skill entry point; keep concise (< 500 lines, target <= 12 KiB) |
| `references/` | Phase-specific detail loaded on demand |
| `assets/` | Templates used by the skill (`AGENTS.md`, ADR, README, SKILL) |
| `docs/images/` | README wordmark (`title-light/dark.svg`) and diagrams (workflow and benchmark, English and Indonesian) |
| `install.sh` | Multi-CLI installer with detection, interactive selection, and flags |
| `scripts/validate.sh` | Local validation for installer syntax, skill frontmatter, and referenced files |
| `README.md` | Public documentation in English, install instructions, benchmark |
| `README.id.md` | Indonesian translation of the README; keep in sync with `README.md` |

## Constraints

### MUST

- Keep `SKILL.md` frontmatter valid: `name: easy-setup` matching the folder, `description` <= 1024 chars.
- Keep references one level deep from `SKILL.md` and ensure every referenced file exists.
- Use only real, verifiable commands in docs and reports; never invent test results.
- Preserve existing user files in `install.sh`: refuse to overwrite or remove a directory whose `SKILL.md` is not `easy-setup`.
- Support non-interactive use and pipe installation (`curl ... | bash -s -- ...`).
- Update `README.md` and `README.id.md` when installation behavior, supported CLIs, or benchmark numbers change; keep both in sync.
- Keep the README header wordmark images in `docs/images/` (`title-light.svg`, `title-dark.svg`) plain and transparent, matching the `easy-setup` brand.
- Keep claims in `README.md` backed by measured evidence or marked as estimates.

### NEVER

- Do not add mandatory wikis, forced template files, or tool-specific jargon to the skill.
- Do not merge unrelated changes or reformat existing files without reason.
- Do not overwrite an existing OMP config; only append to `skills.includeSkills` when present and missing the skill.
- Do not use marketing language or unverified performance claims in docs.

## Commands

| Task | Command |
|------|---------|
| Validate skill and installer | `./scripts/validate.sh` |
| Syntax check installer | `bash -n install.sh` |
| List targets and destinations | `./install.sh --list` |
| Dry run for detected CLIs | `./install.sh --dry-run --all` |
| Install locally (interactive) | `./install.sh` |
| Uninstall from a CLI | `./install.sh --uninstall --cli omp` |

## Definition of Done

1. Requested behavior implemented without unrelated changes.
2. `./scripts/validate.sh` passes after edits to the skill or installer.
3. `./install.sh --list` and `--dry-run --all` run cleanly.
4. Skill frontmatter and referenced files validated after skill edits.
5. README updated (English and Indonesian) if user-facing behavior or measurements changed.

## Git workflow

- Conventional commit subjects, one line when requested (for example `feat: add easy-setup skill`).
- Do not commit or push without explicit user approval.
