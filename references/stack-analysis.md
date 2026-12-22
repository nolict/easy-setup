# Stack analysis and constraints

Goal: know the stack and versions actually in use, then use docs matching those versions.

## Evidence sources

| Ecosystem | Manifest | Lockfile | Tool version |
|-----------|----------|----------|--------------|
| Node/JS/TS | `package.json` (`dependencies`, `engines`, `scripts`) | `pnpm-lock.yaml`, `package-lock.json`, `yarn.lock`, `bun.lock*` | `node --version`, `npm/pnpm/yarn/bun --version` |
| Python | `pyproject.toml`, `requirements*.txt` | `uv.lock`, `poetry.lock`, `Pipfile.lock` | `python --version`, `uv --version` |
| Go | `go.mod` | `go.sum` | `go version` |
| Rust | `Cargo.toml` | `Cargo.lock` | `rustc --version` |
| Java/Kotlin | `pom.xml`, `build.gradle*` | lockfile if present | `java --version` |
| PHP/Ruby | `composer.json`, `Gemfile` | `composer.lock`, `Gemfile.lock` | `php --version`, `ruby --version` |

Never infer versions from memory. Read them from manifests, lockfiles, or tool output.

## Version-matched official documentation

1. Find the installed version of the package/framework.
2. Read matching docs:
   - Docs bundled with the package: `node_modules/<pkg>/README.md`, `.d.ts` types, `CHANGELOG.md`, `docs/`.
   - Official `llms.txt` when the vendor provides one.
   - Official docs at the matching version; check the version selector.
   - Tool help: `<tool> --help`, `<tool> <command> --help`, `go doc <pkg>`.
3. Do not guess config flags, CLI options, or API signatures. Check docs/help or ask.

## Constraints that affect design

Record only relevant ones:

- Security and privacy: personal data, regulation (e.g. Indonesia UU PDP 27/2022, GDPR), authentication, isolation.
- Dependency licenses and compatibility.
- Deploy target/platform (server, serverless, container, mobile, browser, offline).
- Performance limits: latency, throughput, data size.
- Team skills and consistency with the existing repo.
- Lifespan: project size, MVP vs production.

## Dependency policy

- Add a dependency only for clear value; not for trivial code.
- Check maintenance, license, size, and known vulnerabilities.
- Never mix package managers; follow the repo lockfile.
- Do not upgrade dependency versions without need or request.
- Existing projects: keep the current stack unless the user asks to migrate.

## Output

```text
Stack:
| Component | Version | Evidence |
|-----------|---------|----------|
| <...> | <...> | <file/command> |

Constraints:
- <...>

Official docs used:
- <URL/file + version>
```
