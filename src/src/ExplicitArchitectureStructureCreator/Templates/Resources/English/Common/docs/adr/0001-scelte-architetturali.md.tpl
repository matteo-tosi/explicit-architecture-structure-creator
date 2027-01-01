# 0001 — Foundational architectural choices

- **Status**: accepted
- **Date**: {{Date}}

## Context

Explicit Architecture ([`docs/architettura/EXPLICIT_ARCHITECTURE.md`](../architettura/EXPLICIT_ARCHITECTURE.md))
intentionally leaves some choices open. To make the project consistent and understandable even for beginners,
{{ProjectName}} fixes them here. Changing them requires a new ADR.

## Decisions

1. **Modular monolith.** One deployable, divided into decoupled components (bounded contexts). No microservices without a concrete need.
2. **CQRS with an in-process bus.** Each use case is a Command or Query sent to a bus; the bus routes it to its Handler.
   {{BusDecision}}
3. **The Handler contains the use case.** Do not create separate Application Services; extract them only when the same orchestration
   is needed by multiple handlers.
4. **Cross-component events in Shared Kernel.** Typed identifiers and domain events crossing boundaries belong in
   `SharedKernel/Component/<Nome>Component/`. The receiving component listens through a Listener. Events contain only identifiers, value objects and simple types.
5. **Per-aggregate repositories as write ports** (`I<Aggregato>Repository` in the component's `Application/Repository/`) and
   **dedicated read ports** (`I<Aggregato>Query` in `Application/Query/`). Abstract the repository, not the ORM.
6. **Domain events are recorded by the aggregate and published by the repository** after saving.
7. **Ports to shared technical tools** in `Core/Port/<Tool>/`, adapters in `Infrastructure/<Tool>/<Vendor>/`.
8. **Folder names:** `Component/` (singular) for components.
9. **Dependency rules are verified by automatic tests** run alongside the other tests.
   {{EnforcementDecision}}

## Consequences

- The structure is predictable: every use case has exactly one place to look for it.
- Adding a channel (CLI, API, job) does not require changing Core.
- There is more "ceremony" (command + handler + result for each use case): the price of predictability.
- Cross-component communication is logically asynchronous: a component cannot rely on another component's immediate result.
