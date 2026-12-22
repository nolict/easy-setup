# Architecture: right-sized, modular, secure, scalable

Goal: choose the simplest architecture that meets current needs and stays easy to change.

## Principles

- **KISS**: the simplest solution that solves the problem.
- **YAGNI**: do not build for needs that do not exist yet.
- **DRY**: one concept, one source of truth. Similar code that changes for different reasons stays separate.
- **SOLID in practice**:
  - One module/function has one reason to change (SRP).
  - Extend through small seams, without premature abstractions (OCP).
  - Small interfaces shaped by the consumer (ISP).
  - High-level modules depend on abstractions; infrastructure is injected at the edge (DIP).
  - Implementations honor their contracts (LSP).
- **Clean and modular**: separate transport (HTTP/UI/CLI), domain logic, and data access. Business logic must not import framework/database details.
- **Pure core, thin edges**: decisions live in pure functions; I/O, time, and randomness stay at the edges and are injected.

## Fit the architecture to the need

| Need | Suggested shape | Avoid |
|------|-----------------|-------|
| Small script/CLI | Flat modules, small functions, I/O at edges | Repository/service layers for their own sake |
| Small-medium web/API | Feature-based modular monolith; simple 3 layers only if useful | Microservices, event bus/CQRS without need |
| Multiple apps/packages | Workspace monorepo; share only what is genuinely shared | Copy-pasted code across packages |
| Team scale/separate deploys/measured load | Split services or add queues after evidence | Splitting early |
| Frontend | Feature components; local state when enough | Global state for everything |

Do not add queues, caches, microservices, or layered abstractions without a measured reason.

## Module rules

- Organize by domain/feature. Each module exposes a small public API and hides internals.
- One-way dependency: transport -> domain -> data abstractions. Domain knows no framework details.
- Read and validate configuration once at startup; pass typed config down.
- Handle errors explicitly with context; never swallow errors.
- If a unit is hard to test without heavy mocking, the design is too coupled; fix the design, not the test.

## Scalability where relevant

Apply only to the application type:

- Stateless processes; state in shared stores (DB/cache/object storage).
- Paginate every list; cap request/payload size; stream large data; never load unbounded data into memory.
- Efficient data access: index filtered/joined/sorted columns, avoid N+1, select needed fields, connection pooling.
- Move slow/retryable work (email, reports, third-party calls) to background jobs.
- Make retryable writes idempotent (idempotency keys, upserts).
- Timeout every outbound call; retry with backoff and jitter only for idempotent operations.
- Cache only measured hot paths, with explicit TTL and invalidation.
- Concurrency safety: transactions, unique constraints, or optimistic locking.
- Frontend: route-level code splitting, lazy-load heavy components, virtualize long lists.
- Minimal observability: health checks and structured logs; metrics where there is a production service.

## Security and testability by design

- Validate all input at boundaries; define trust boundaries explicitly.
- Design business-logic units so they can be unit-tested without external services.
- Details: `references/quality-security.md`.

## Existing projects

- Map existing modules and patterns; do not rewrite the architecture.
- Fix only boundaries causing real problems (e.g. business logic leaking into controllers).
- Change incrementally with small diffs; preserve public behavior unless asked.

## Output

Short summary: main modules, responsibilities, dependency direction, data flow, and decisions recorded as ADRs. Use a Mermaid diagram only if it clarifies.

```mermaid
flowchart LR
  UI[Transport: HTTP/UI/CLI] --> D[Domain]
  D --> A[Data abstraction]
  A --> DB[(Database)]
```
