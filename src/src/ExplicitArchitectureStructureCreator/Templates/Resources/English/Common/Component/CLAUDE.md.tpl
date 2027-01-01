# Components (bounded contexts) — rules

Each `<Nome>Component` subfolder is an isolated **domain module** (package by component, "screaming architecture":
the structure must say what the application does). Adapters and generic libraries are **not** components.

## Iron rule

> A component has **no reference** to another component's code: no classes, interfaces, enumerations or DTOs.

If two components need to collaborate:

| Need | Solution |
|------|----------|
| A needs something to happen in B | A emits an **event** (class in `SharedKernel`); B has a **Listener** that listens to it. |
| A needs to know the identity of B's data | Use B's **typed identifier** in `SharedKernel` (never the entity). |
| A needs to read B's data | A **read-only query** (A's read port) or a local copy updated by B's events. |
| A needs to modify B's data | **Forbidden.** Emit an event and let B modify its own data. |

## Anatomy of a component

```
<Nome>Component/
├── CLAUDE.md                       ← component card: purpose, language, emitted/listened-to events
├── Application/
│   ├── Command/<CasoDUso>/          ← <CasoDUso>Command + Handler + Result
│   ├── Query/<CasoDUso>/            ← <CasoDUso>Query + Handler + Result (+ DTO)
│   ├── Query/I<Aggregato>Query      ← READ port (implemented in Infrastructure)
│   ├── Listener/                    ← <Evento>Listener: event reactions (including other components' events)
│   └── Repository/                  ← I<Aggregato>Repository: WRITE port (implemented in Infrastructure)
└── Domain/
    └── <Aggregato>Aggregate/        ← aggregate root, child entities, value objects, enumerations, domain services
```

- Start simple: **do not create folders with a single class** unless specified by the structure above.
- Create a new component with `/nuovo-componente`, which also updates Shared Kernel, tests and documentation.
- The component name is a singular domain term (`Billing`, `Catalog`), with the `Component` suffix on the folder.
