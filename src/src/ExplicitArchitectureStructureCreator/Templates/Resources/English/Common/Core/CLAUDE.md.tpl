# Application Core — rules

The Core **is** the application: it contains all the business logic of {{ProjectName}}.
It must compile, run and be tested **without** a database, network, web framework or UI.

## Contents

| Folder | Contents |
|--------|----------|
| `Component/` | One subfolder for each bounded context (`<Nome>Component`). See `Component/CLAUDE.md`. |
| `Port/` | Interfaces to external tools shared between components. See `Port/CLAUDE.md`. |
| `SharedKernel/` | Identifiers, events and value objects used by multiple components. See `SharedKernel/CLAUDE.md`. |

## Dependency rules

- The Core does **not** {{ImportVerb}} anything from `Infrastructure` or `UserInterface`.
- The Core does **not** use vendor libraries (ORM, HTTP clients, email SDKs, web frameworks). If a tool is needed → a port in `Port/` + an adapter in Infrastructure.
- Within a component: `Domain` does not depend on `Application`; `Application` may use `Domain`.
- A component depends only on itself, `SharedKernel`, `Port` and the language's base libraries (language extensions).
- `SharedKernel` does not depend on any component.

## Layers, from the outside to the center

1. **Application** — use cases (command/query + handler), event listeners, the component's persistence ports. Orchestrates; **contains no business rules**.
2. **Domain Service** — logic involving multiple entities that belongs to none of them.
3. **Domain Model** — entities, aggregates, value objects, enumerations, domain events. The center: depends on nothing.

Outer layers may call any inner layer directly: **do not** create pass-through classes with no logic.

{{StackNotes}}
