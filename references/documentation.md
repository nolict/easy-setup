# Documentation with Diátaxis

Goal: documentation that matches reader needs, avoids bloat, and stays current.

Language: respond and write project docs in the language of the user's request. Keep identifiers, paths, and code unchanged.

## Docs-first gate

Before scaffolding or restructuring, draft the docs that state what will be built:

- `README.md` draft (purpose, prerequisites, planned commands, structure, links).
- Architecture/design doc.
- ADR(s) for hard-to-reverse decisions.
- Implementation and verification plan.

The user confirms the docs-first plan before structural changes, unless they explicitly authorized autonomous execution.

## Four documentation types (Diátaxis)

| Type | Reader need | Shape | Example |
|------|-------------|-------|---------|
| Tutorial | Learn by doing | Ordered steps, guaranteed outcome | `docs/tutorials/first-run.md` |
| How-to | Complete a specific task | Steps for one goal | `docs/how-to/deploy.md` |
| Reference | Look up technical facts | Accurate, complete, scannable | `docs/reference/config.md`, API/CLI reference |
| Explanation | Understand concepts and why | Discussion, context, decisions | `docs/explanation/architecture.md`, ADRs |

Rules:

- Do not mix types in one page.
- Create only the types the project needs; small projects often do not need all four.
- Never create doc pages without a real reader/need or with placeholder headings.
- Link between docs; never duplicate content.

## Minimal recommended shape

- `README.md`: entry point - purpose, prerequisites, install, run, test, short structure, doc links.
- `docs/`: only folders in use, e.g. `how-to/`, `reference/`, `explanation/`, `adr/`.
- Do not generate a full docs tree with empty placeholder pages.

Template: `assets/README.template.md`.

## Writing style

- Match the language and conventions of the repo; for new projects use the user's request language.
- Short, active, concrete sentences; explain technical terms on first use.
- Real examples matching installed versions; never invent output or features.
- Describe current behavior only; history belongs in a changelog if the project has one.
- No marketing language, no unverified claims.
- Do not translate identifiers, paths, or technical names.

## ADR (Architecture Decision Record)

Write an ADR when a decision is expensive to reverse: framework, database, architecture pattern, external integration, public contract change.

- Location: `docs/adr/NNNN-<kebab-title>.md`.
- Template: `assets/ADR.template.md`.
- Status: `proposed`, `accepted`, or `superseded by NNNN`.
- Accepted ADRs are immutable for changing decisions; write a new superseding ADR.

## Maintenance

- Update docs in the same change when behavior or configuration changes.
- Delete docs that are inaccurate or unused.
- Do not auto-generate large wikis/changelogs that nobody reads.
