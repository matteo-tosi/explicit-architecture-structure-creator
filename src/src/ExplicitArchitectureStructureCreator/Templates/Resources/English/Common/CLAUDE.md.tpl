# {{ProjectName}} — Instructions for Claude Code

This project follows **Explicit Architecture** (Herberto Graça): DDD + Ports & Adapters + Onion/Clean + CQRS.
These instructions apply to the **entire** repository. Every important folder has its own `CLAUDE.md` with more specific rules:
**always read the `CLAUDE.md` of the folder you are working in** (and those of its parent folders).

People working on this project may be beginners: when proposing a change, **explain in one sentence where it belongs and why**
(e.g. "I put the discount rule in the `Order` entity because it is domain logic").

## Golden rules (non-negotiable)

1. **Dependencies point toward the center.** `UserInterface` → `Core` ← `Infrastructure`. The Core knows neither UI nor Infrastructure.
2. **Business logic belongs in the Domain** (entities, value objects, domain services). Never in controllers, CLI commands, views or adapters.
3. **The Application layer orchestrates; it does not decide**: load from the repository, call the domain, save, publish events.
4. **One component does not know another component**, not even its interfaces. Communication uses only **Shared Kernel events and types**.
5. **Every external tool goes through a port** (a Core interface modeled on Core needs) and an **adapter** in Infrastructure.
6. **CQS**: commands change state and return at most an outcome/identifier; queries read and change nothing.
7. **Names = domain language** (see `docs/LINGUAGGIO_UBIQUO.md`) + architectural role (`{{CreateSampleName}}Command`, `I{{SampleName}}Repository`). Use **whole words, never abbreviations**, including indexes, temporary variables, files and namespace/folder segments. Only documented compatibility exceptions for keywords, APIs/frameworks and invariant technical contracts are allowed; no blanket acronym exemption.
8. **No `Utils`, `Helpers`, `Common`, `Manager` folders/packages.** Everything has a place and a role.
9. **Do not introduce advanced patterns** (event sourcing, microservices, new buses, new libraries) without a concrete need and a new ADR.
10. **Every change ends with successful builds and tests**, including architectural checks.

{{Guardrails}}

## Repository map

```
{{ProjectName}}/
├── CLAUDE.md                         ← you are here: global rules
├── .claude/commands/                 ← guided commands (/nuovo-componente, /nuovo-caso-uso, ...)
├── docs/                             ← project documentation, ALWAYS up to date (rule 12)
│   ├── architettura/                 ← complete theory, naming conventions
│   ├── adr/                          ← architectural decisions (read 0001 first)
│   ├── business-logic/               ← components, domain rules, use cases
│   ├── infrastructure/               ← adapters, persistence, configuration, integrations
│   ├── api-e-interfacce/             ← API/CLI contracts, DTOs, errors
│   ├── testing/ · operations/        ← test strategy · build, CI, release
│   ├── standard/                     ← guardrails: language, documentation, formatting
│   └── LINGUAGGIO_UBIQUO.md          ← domain glossary
├── {{CorePath}}/                     ← APPLICATION CORE (CLAUDE.md)
│   ├── Component/<Nome>Component/    ← one bounded context per folder
│   │   ├── Application/              ← use cases: commands, queries, handlers, listeners, persistence ports
│   │   └── Domain/                   ← entities, value objects, domain services
│   ├── Port/<Tool>/                  ← ports to external tools (email, clock, storage, ...)
│   └── SharedKernel/                 ← identifiers, events, shared value objects (MINIMAL)
├── {{InfrastructurePath}}/           ← DRIVEN ADAPTERS: implement ports (CLAUDE.md)
├── {{UserInterfacePath}}/            ← DRIVING ADAPTERS: API, CLI, web (CLAUDE.md)
└── {{TestsPath}}/                    ← Core tests and architectural tests (CLAUDE.md)
```

## Where does the code belong? (decision tree)

| I am writing... | It belongs in |
|-----------------|---------------|
| A business rule, calculation, invariant | `Component/<X>Component/Domain/` (entity / value object / domain service) |
| A use case that modifies data | `Component/<X>Component/Application/Command/<CasoDUso>/` |
| A use case that reads data | `Component/<X>Component/Application/Query/<CasoDUso>/` |
| A reaction to an event | `Component/<X>Component/Application/Listener/` |
| An interface for saving/reading an aggregate | `Component/<X>Component/Application/Repository/` and `.../Query/` |
| An interface to an external tool used by multiple components | `Core/Port/<Tool>/` |
| Identifiers, events or value objects used by multiple components | `Core/SharedKernel/` |
| A concrete port implementation (database, SMTP, HTTP) | `Infrastructure/<Tool>/<Vendor>/` |
| An endpoint, CLI command, page | `UserInterface/...` |

## Required workflow for every change

1. Read the relevant folder's `CLAUDE.md` and `docs/adr/0001-scelte-architetturali.md`.
2. Identify the affected **component**; if it is needed but does not exist, use `/nuovo-componente`.
3. Start at the **center**: domain (with tests), then Application, ports/adapters, and finally UI.
4. Use guided commands: `/nuovo-caso-uso`, `/nuova-porta`, `/nuovo-evento`.
5. Run **`/verifica-architettura`** (or the commands below) and fix every violation before declaring completion.
6. For a new architectural decision, write an ADR in `docs/adr/` starting from `0000-template.md`.

## Commands

{{Commands}}

## Delivery checklist

- [ ] Code is in the correct layer and component (table above).
- [ ] No Core {{ImportKeyword}} of UserInterface/Infrastructure or another component.
- [ ] No business logic in controllers, CLI commands, adapters or handlers.
- [ ] External tools go through ports; ports do not mirror library APIs.
- [ ] Cross-component events are in Shared Kernel, in the past tense, without complete entities.
- [ ] Names use ubiquitous language and declare their role.
- [ ] Domain/use-case tests added or updated, using port mocks (no database/HTTP).
- [ ] Build, tests and architectural checks pass.
- [ ] Code in {{CodeLanguage}}, comments in {{CommentsLanguage}}, documentation in {{AiDocumentationLanguage}}: independent preferences, including document code blocks.
- [ ] Modifiable identifiers use whole words without abbreviations; only invariant API/technical-contract exceptions.
- [ ] Commit messages and branch names in English; no imposed conversation language.
- [ ] Documents in `docs/` related to the change updated (`/aggiorna-documentazione`).
- [ ] Code formatting verification passes.

## What NEVER to do

- Modify another component's data (it may only be **read**, read-only).
- Expand Shared Kernel "for convenience": every addition affects all components.
- Add entity methods solely for UI convenience.
- Use framework/vendor types (ORM, HTTP, third-party SDKs) inside Core.
- Create empty proxies/services that forward calls without logic.
- Disable, skip or "adjust" architectural tests to make them pass.
- Add dependencies/packages without asking the user for confirmation.
- Deliver a change without updating related documentation in `docs/`.
- Confuse the three language preferences or impose them on conversation: apply `{{CodeLanguage}}`, `{{CommentsLanguage}}` and `{{AiDocumentationLanguage}}` independently as defined in `docs/standard/LINGUA_CODICE_E_DOCUMENTAZIONE.md`.
- Disable formatting or lint rules to pass a check.

{{StackNotes}}

## Further reading

- `docs/architettura/EXPLICIT_ARCHITECTURE.md` — complete theory (principles, CQRS, events, anti-patterns).
- `docs/architettura/CONVENZIONI_NAMING.md` — naming files, classes and folders.
- `docs/adr/` — why the project is structured this way.
