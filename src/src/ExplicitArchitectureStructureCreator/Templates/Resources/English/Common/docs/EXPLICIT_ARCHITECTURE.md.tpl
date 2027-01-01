# Explicit Architecture — Instructions for Claude Code

> **Complete theoretical reference.** For {{ProjectName}}, the open choices in this document have already been decided in
> [`docs/adr/0001-scelte-architetturali.md`](../adr/0001-scelte-architetturali.md), and the concrete folder structure is in
> [`/CLAUDE.md`](../../CLAUDE.md). In case of differences (e.g. `Components/` here versus `Component/` in the project), **the ADR takes precedence**.

> This document instructs an agent (Claude Code) on Herberto Graça's **Explicit Architecture** and how to respect it when designing, writing or modifying software.
> Synthesis of: DDD, Ports & Adapters (Hexagonal), Onion, Clean Architecture, CQRS, Event-Driven and SOA.
> Read it in full before creating or modifying code. These rules are **guidelines**: "the application is the territory"; the actual use case determines the rigor required. Where a choice remains open, decide it in context and make it explicit.

---

## 1. Guiding principles

- **Low coupling, high cohesion**: every choice should make change easy, fast and safe.
- **Business logic is the center**: isolate it from delivery mechanisms (web, CLI, API) and tools (databases, search engines, third-party APIs, frameworks).
- **Dependencies always point toward the center.** Nothing inside knows anything outside.
- **Architecture must be explicit in code**: folder structure, namespaces and names must reveal domain and architectural role. Architecture exists anyway; the choice is whether to control it.
- **Decoupling granularity**: choose according to functional requirements, time horizon, expected application lifetime and team experience. Do not introduce complex patterns (buses, event sourcing, microservices) without a real need.

---

## 2. The three fundamental blocks

| Block | Contents |
|-------|----------|
| **User Interface** | Any delivery mechanism: web, REST/GraphQL API, CLI, mobile, webhook. Including non-human callers. |
| **Application Core** | Business logic. It is "the application". It must not depend on which UI activates it or which tools it uses. |
| **Infrastructure** | Code connecting Core to tools: databases, search engines, queues, SMS clients, third-party APIs. |

Typical flow: `UI → Application Core → Infrastructure → Application Core → UI (response)`.

### Tools: driving versus driven

- **Driving (primary)**: tools telling the application what to do (web server, CLI console).
- **Driven (secondary)**: tools the application tells what to do (database engine, search engine, email service).

This distinction determines how the connecting code is built.

---

## 3. Ports & Adapters

### Port
- Core entry/exit point, **consumer-agnostic**. Usually an interface (or several interfaces + DTOs).
- **Ports live INSIDE Core.**
- **Model the port on Core needs, never on the tool API.** If it mirrors the external library, you have failed: replacing it will be impossible.

### Adapter
A class converting one interface into another: implements one interface and receives the other through its constructor, translating and forwarding calls.

| | **Driving (primary) adapter** | **Driven (secondary) adapter** |
|---|---|---|
| Side | UI | Backend / tool |
| Role | Starts actions on Core | Reacts to Core actions |
| Examples | Controller, CLI command, view | Repository, search-engine wrapper, ORM, SMS client |
| Port | Core exposes the port (use case). The adapter **uses** it, receiving it through constructor injection. | The port is in Core. The adapter **implements** it and is injected where the port is typed. |
| Location | Outside Core (`UserInterface`) | Outside Core (`Infrastructure`) |

With a Command/Query Bus, the driving adapter constructs a Command or Query and passes it to the bus.

### Inversion of control
Adapters depend on the tool **and** the port; Core depends only on the port. The tool can change without changing Core.

### Examples
- **Search engine**: `UserSearchInterface` port in Core; `UserSearchSolrAdapter` and `UserSearchElasticsearchAdapter` in Infrastructure. Switching SOLR to Elasticsearch = new adapter + dependency-injection configuration change. A factory may select the adapter at runtime.
- **Multiple delivery mechanisms**: the `UserProfileUpdate` use case (Application Service) is invoked by a web controller, CLI command and API controller: each is a distinct driving adapter for the same use case.
- **SMS**: port in `Core/Port/SmsClient/`; adapters in `Infrastructure/SmsClient/MessageBird/` and `.../Twilio/`; country-specific configuration selects which to inject.

### Benefits
Technology and vendor isolation, delivery-mechanism isolation, testability (port stubs/mocks; use cases testable without UI or databases), rapid prototyping.

---

## 4. Application Core

Organized in concentric layers (Onion / Clean / DDD). From edge to center: **Application Layer → Domain Layer (Domain Services → Domain Model)**.

### Dependency rule
1. Outer layers depend on inner layers; **inner layers know nothing about outer ones**.
2. Inner layers define interfaces; outer layers implement them (architectural Dependency Inversion).
3. Outer layers may call **any inner layer directly**: no logic-free proxy methods/classes just to "pass through" a layer.
4. Core must compile and run without infrastructure or delivery mechanisms; tests replace adapters with mocks.
5. Data crossing a boundary takes the form most convenient for the inner circle.
6. Entities depend on nothing outside the domain (unlike traditional layered architecture, where entities may use repositories).

### 4.1 Application Layer
Contains **use cases** (activated by one or more UIs) and **orchestrates** the domain. **Contains no business logic.**

Contents:
- **Application Services** and their interfaces.
- **Ports** to tools (ORM/persistence, search, messaging, etc.).
- **Commands / Queries and their Handlers** (when using a bus).
- **Application Events**: use-case side effects (email, push notifications, third-party notifications, starting a use case in another component).

**Typical Application Service steps:**
1. Use a repository to find one or more entities.
2. Tell entities to execute domain logic.
3. Use the repository to persist changes.

**Command Handler** — open choice: (a) contains all use-case logic, or (b) only wiring that delegates to an Application Service. Use (b) only when logic must be reused across handlers or services already exist; otherwise (a).

**Application Service interface**: optional. Often omitted because services are internal and rarely replaced; add one when test doubles or multiple implementations require it.

### 4.2 Domain Layer
Domain-specific data and logic, **independent of the processes activating them**. Does not know Application Layer.

- **Domain Service**: logic involving multiple entities that belongs to none of them. Belongs here (not in Application Layer) for reuse. May use other Domain Services and Domain Model; **knows neither Application Services nor Repositories**.
- **Domain Model** (the center, dependent on nothing external): Entity, Value Object, Enum and other domain objects.
- **Domain Events**: emitted when data changes, carrying new values (useful for Event Sourcing).

### 4.3 Repositories and persistence — open choice
Two possible abstractions:
- **Persistence interface**: abstracts the ORM (change ORM without changing Core).
- **Repository interface**: abstracts persistence engine and query language (change MySQL → MongoDB: same persistence interface, new repositories).

Repository interfaces as ports are the simplest option; an ORM port is more "correct". Decide as a team and document the choice.

---

## 5. Essential DDD

- **Ubiquitous Language**: shared vocabulary between business, technology and code, without ambiguity. Classes, methods, properties and modules must use domain terms; if the language changes, **refactor the code**.
- **DDD layers**: User Interface, Application, Domain, Infrastructure (mapped to this document's blocks).
- **Bounded Context**: model divided into isolated parts, each with its own context. Isolation through decoupled technical logic, separate codebases, separate database schemas or team organization. Criteria (Jacobson): strong internal functional cohesion, weak coupling between subsystems, grouping what changes together, minimizing inter-subsystem communication.
- **Anti-Corruption Layer (ACL)**: middleware between two subsystems so each depends on the ACL instead of the other. Adapts APIs, translates data/commands, establishes communication. Essential with legacy or uncontrolled systems: prevents another model from "contaminating" yours.
- **Shared Kernel**: domain/application code shared between components to keep them decoupled (see §7). **Small; do not modify without consulting consumers.**
- **Generic Subdomain**: a subdomain not application-specific (e.g. finance, authentication). Use an existing library; if building it, keep it outside main code (package through a dependency manager).

---

## 6. Components — "package by component"

Beyond layers, segregate code by **subdomain / bounded context** ("screaming architecture": structure declares what the application does). Examples: Authentication, Authorization, Billing, User, Review, Account.

- **Not** "package by layer", and not merely "package by feature": package by **component**.
- A component is a **domain module**. Adapters and generic libraries are not components.
- Bounded contexts such as Authentication/Authorization may be treated as external tools: wrap them in an adapter behind a port.
- **Strict rule: a component has no reference to code units in another component, not even interfaces.** Dependency injection and Dependency Inversion alone are insufficient: architectural constructs (events, Shared Kernel, discovery service) are needed.

---

## 7. Cross-component communication

### 7.1 Activating logic in another component
- A emits an **application/domain event** through an **event dispatcher**; B listens and acts. A depends on the dispatcher, not B.
- If the event class belongs in A, B becomes coupled to A → put the event in **Shared Kernel**.
- For synchronous/immediate needs: a **discovery service** queried by A (or forwarding the request to B).
- Works in monoliths and distributed systems.

### 7.2 Obtaining data from another component
- A component **may read** any data, but **cannot modify** data it does not own.
- **Shared storage**: a query object reads another component's data read-only.
- **Segregated storage**: each component owns its data (single source of truth) and keeps **local read-only copies** of others' data. The owner emits domain events with changes; copy holders listen and update (eventual consistency).

### 7.3 Shared Kernel
- Contents: events (domain and application) and the data types they use (entity identifiers, value objects, enumerations), specification objects. **Never complete entities in events** (hard to serialize).
- Must be **minimal** and **decoupled** from the rest: components depend on the kernel, not each other. Core depends on Shared Kernel, which lies *below* concentric layers and depends on no other code. Easy to extract as a library (useful if a bounded context becomes a microservice).
- In polyglot systems: neutral-format definitions (JSON/XML/YAML), from which each component generates its implementation.
- In a monolith, the event may belong to the emitting component for convenience.

---

## 8. Control flow

Controllers (driving adapters) sit outside Core and enter it.

### Without a Command/Query Bus
- The controller depends on an **Application Service** (command) or a **Query** (read).
- **Query path**: Query returns a **DTO** → ViewModel (may contain view logic) → View.
- **Command path**: Application Service depends on Repositories (returning Entities), optionally Domain Services and an event dispatcher.

### With a Command/Query Bus
- The controller depends on the **Bus** and a Command or Query: instantiates the message and passes it to the bus.
- Bus, message and Handler **do not reference one another**: the message→handler mapping is in configuration.
- The Handler may contain all logic; extract an Application Service only for reuse across handlers.

### Clean Architecture (EBI) — equivalent variant
Controller constructs Request Model → calls Interactor (use case) through boundary → Interactor retrieves Entity through gateway interface, orchestrates, builds Response Model → Presenter/ViewModel → View. The author's preferred variant: Interactor returns a DTO and the controller responds to the client (MVP).

---

## 9. CQS / CQRS

- **CQS** (Meyer): a method is either a *query* (returns data, no side effects) or a *command* (changes state, returns no data). "Asking a question should not change the answer."
- **Command**: encapsulates a business process and user **intent** (e.g. `RegisterUser`, not generic "update"). Intent commands and simple CRUD may coexist without being confused.
- **Command ≠ Handler**: the Command is a **DTO** (data); the **Handler** contains logic (`execute(Command): void`).
- **Command Bus**: central dispatcher. Natural place for cross-cutting concerns, added as nested **decorators**: validation before the handler, database transaction, synchronous/asynchronous queuing. Asynchrony improves responses and allows replaying failed commands.
- **Query side**: returns data only; domain entities, ORM hydration and aggregates are **unnecessary**: retrieves the raw data the template needs. Possible optimizations: separate read store, database view, document/key-value store. Query objects or query buses return data or ViewModels.
- **Command side**: behavior-oriented (DDD). No reads: entities expose no internal state, repositories have few methods beyond `GetById`, aggregates are designed around behavior, ORM relationships can often be removed (keeping foreign keys).
- **Events**: after a successful command, the handler publishes an event named like the command **in the past tense**.
- CQRS is **optional and partially applicable** (command side only, or without a bus). Use it only if needed.

---

## 10. Event-Driven Architecture

**When to use events:** (1) decoupling components; (2) slow, non-urgent asynchronous tasks (e.g. email after an order); (3) audit logs of state changes. Otherwise avoid them: overuse creates "spaghetti" flows that are impossible to follow.

- **Dispatcher**: generic, independent library.
- **Event**: describes something **already happened**; belongs in Shared Kernel (in a monolith, it may belong to the emitting component).
- **Event Listener**: reacts to an event (name: `UserRegisteredEventListener`); the default.
- **Event Subscriber**: reacts to several events; may violate SRP, so use it with one clear intent.

**Patterns (Fowler):**
- **Event Notification**: minimal events (identifiers, timestamps). Resilient, low latency; spaghetti risk.
- **Event-Carried State Transfer**: the owner publishes the complete new version; consumers keep a read-only copy. No remote calls, greater resilience; cost: duplicated data and consumer complexity.
- **Event Sourcing**: store all state changes as append-only events; derive state by replaying them. Corrections through *reversal transactions*, not deletion. Snapshots avoid full replay; projections support analysis.
  - Risks: external side effects during replay (disable in "replay mode"), external queries (save original values), changing business rules (use a strategy per period).
  - Rules: "dumb" events (record *what* changed, not why); external interactions must not depend on events.

Costs: conceptual and technical complexity, harder debugging and testing. Apply each pattern only where benefits outweigh complexity.

---

## 11. SOA and Microservices (when more is needed)

Start with **a monolith with decoupled components/bounded contexts**. SOA/microservices add stricter boundaries as teams and codebases grow,
and should be adopted **only for a real need** for evolution, scalability or independent deployment.

- SOA principles: composability, reusable business services, technology independence, autonomy.
- Model services on **business subdomains**; each service is a bounded context hiding implementation.
- **Do not expose raw CRUD** as a service (pushes rules onto callers and risks data integrity).
- Prefer **explicit, coarse-grained** remote calls; neutral message formats (JSON/XML) over reliable channels.
- Microservices: small autonomous services, each owning its state; "smart endpoints, dumb pipes"; business logic only in services (never in the bus).
- Costs: operational complexity (DevOps), eventual consistency everywhere, harder testing, API change management.
- **Ravioli anti-pattern**: too many overly small services without independent domain meaning.
- ESB: suitable only for integrating applications you do not own; risks centralized logic and a single point of failure.

---

## 12. Folder / namespace structure

```
src/
├── UserInterface/                 # driving adapters
│   ├── Api/                       # REST, webhooks, legacy SOAP, GraphQL
│   │   └── <UiName>/              # one namespace per API, if needed
│   ├── Cli/
│   └── Website/                   # e.g. user site, administration site
│       └── <UiName>/
├── Infrastructure/                # driven adapters
│   └── <ToolType>/                # Orm, MessageQueue, SmsClient, ...
│       └── <Vendor>/              # Doctrine, Propel, MessageBird, Twilio, ...
└── Core/
    ├── Components/
    │   └── <Component>/
    │       ├── Application/       # use cases, application services, handlers, application events
    │       └── Domain/            # entities, value objects, domain services, domain events
    ├── Port/
    │   └── <ToolType>/            # interfaces (and DTOs, value objects, query objects, builders...) per tool
    └── SharedKernel/              # shared code between components (minimal)
```

*Language extensions* (e.g. an extended `DateTime`, a `Uuid` class) sit alongside these as a separate layer.

### Where things belong

| Element | Location |
|---------|----------|
| Driving adapter (controller, CLI command) | `UserInterface/...` |
| Driving port (use case) | `Core/Components/<Component>/Application/...` |
| Driven port | `Core/Port/<ToolType>/...` |
| Driven adapter | `Infrastructure/<ToolType>/<Vendor>/...` |
| Domain Model / Domain Service | `Core/Components/<Component>/Domain/...` |
| Shared events, identifiers, enumerations | `Core/SharedKernel/...` |

### Rules
- **UI**: separate by delivery mechanism, then individual UI if needed. **Infrastructure**: tool type first, then vendor (allows multiple adapters for the same port, e.g. two SMS providers or two ORMs during migration).
- **Components**: start with classes directly in `Application/` and `Domain/`; create subfolders only as class counts grow; **no single-class folders**. Grouping by subject (invoice) or technical role (repository, service) is a low-impact leaf-level choice that can change.
- **Ports**: one namespace per tool; may contain more than interfaces (value objects, DTOs, builders, query objects, etc.).
- **No `Utils` / `Commons`**: they become a bucket without conceptual cohesion. Packages need **conceptual cohesion and explicit usage rules** (e.g. a CLI client belongs under `Infrastructure/Cli` and implies a Core port).
- **Language extensions**: code that "should be part of the language" but is not; remains under your control; wrap third-party libraries it uses. Decide whether a package counts as "language" according to replacement likelihood (if uncertain, port + adapter).
- Core must never import from `UserInterface` or `Infrastructure`.

---

## 13. Naming

- Names communicate **domain + architectural role**: `InvoiceRepository` says which concept (Invoice) and which role (repository), hence where it belongs and how it is used.
- **Do not suffix everything**: no `...Entity` on entities (redundant noise).
- Event: `UserRegistered` (past tense). Command: imperative intent (`RegisterUser`). Listener: event name + `Listener` (`UserRegisteredEventListener`). Adapter: role + tool (`UserSearchSolrAdapter`).
- Code terms = Ubiquitous Language terms.
- Project-defined modifiable identifiers use meaningful **whole words, no abbreviations**, including indexes, temporary variables, files and namespace/folder segments. Only keyword, API/framework and explicitly invariant technical-contract compatibility exceptions are allowed; no blanket acronym exemption. Preserve architectural suffixes such as `Component`, `Command`, `DomainEvent` and actual generated names. See `CONVENZIONI_NAMING.md` and `../standard/LINGUA_CODICE_E_DOCUMENTAZIONE.md`.

---

## 14. Automatic enforcement

Architectural rules must be **verified automatically in CI**, like tests.
- PHP: **Deptrac** (YAML defining layers and allowed dependencies; can generate a violation diagram).
- .NET: **NetArchTest**.
- Other stacks: use an equivalent (ArchUnit for Java, dependency-cruiser for JS/TS, import-linter for Python, etc.) with the same rules: `Core` does not depend on `UserInterface`/`Infrastructure`; `Domain` does not depend on `Application`; components do not depend on one another (only on `SharedKernel`).

---

## 15. Agent operational checklist

Before writing or modifying code:

1. **Where does this code belong?** UI, Core (Application or Domain, which component) or Infrastructure?
2. **Is it business logic?** If yes → Domain (entity/value object/domain service). If orchestration → Application Service/Handler. Never the controller.
3. **Does Core need an external tool?** First define a **port** in `Core/Port/<ToolType>/` based on Core needs, then an **adapter** in `Infrastructure/<ToolType>/<Vendor>/`.
4. **New UI or channel?** Create a driving adapter invoking the existing use case; do not duplicate logic.
5. **Touches another component?** No direct imports: use an event (+ Shared Kernel), read-only query or discovery service. Never write another component's data.
6. **Read or write?** With CQRS: queries do not use entities, commands do not return data.
7. **Do dependencies point inward?** Check every `import`/`use`.
8. **Does the name use Ubiquitous Language** and indicate its role?
9. **Is an advanced pattern really needed** (bus, events, event sourcing, microservices)? Without a concrete need, do not introduce it.
10. **Add/update Core tests** with port mocks (no database/HTTP required), then rerun architectural checks.

### Anti-patterns / prohibitions

- Business logic in controllers or views.
- Entity methods added to satisfy a template/UI.
- External libraries in Core (type hints, subclasses, direct vendor instantiation).
- Ports mirroring tool APIs.
- Reusable domain logic in Application Layer.
- Entities using repositories; Domain Services knowing Application Services or Repositories.
- A component importing another component's classes (including interfaces).
- Large Shared Kernel, or complete entities in events.
- `Utils`/`Commons` packages.
- Logic-free "proxy" layers just to respect a hierarchy.
- Exposing raw CRUD as a service; overly small microservices (Ravioli).
- Events everywhere (spaghetti flows), or events containing "why" instead of "what".
- Changing Shared Kernel without assessing impact on all components.

---

## 16. Glossary

| Term | Meaning |
|------|---------|
| **Port** | Core interface specifying how a tool uses Core or how Core uses a tool. |
| **Driving / Primary Adapter** | Adapter initiating Core actions (controller, CLI). |
| **Driven / Secondary Adapter** | Adapter implementing a Core port to a tool (repository, client). |
| **Application Service / Use Case** | Orchestrates the domain to accomplish a use case; no business logic. |
| **Domain Service** | Multi-entity domain logic belonging to no single entity. |
| **Entity / Value Object** | Domain Model objects; entities have identity, value objects do not. |
| **Domain Event** | Domain event emitted when data changes. |
| **Application Event** | Use-case side-effect event (email, notifications, etc.). |
| **Command / Query** | Write / read messages (DTOs). |
| **Command Handler** | Executes a Command's logic. |
| **Command/Query Bus** | Dispatcher routing messages to handlers and hosting decorators. |
| **DTO** | Data Transfer Object: data crossing a boundary. |
| **ViewModel** | Data prepared for a view; may contain presentation logic. |
| **Repository** | Entity-access abstraction (persistence and queries). |
| **Component** | Domain module (subdomain / bounded context). |
| **Shared Kernel** | Small shared code between components (events, identifiers). |
| **Bounded Context** | Isolated part of the model with its own context. |
| **ACL** | Anti-Corruption Layer: translates and isolates between two subsystems. |
| **Discovery Service** | Service enabling access to another component without direct coupling. |
| **Ubiquitous Language** | Shared business–technology–code vocabulary. |

---

## 17. Sources

Herberto Graça — https://herbertograca.com :
1. Domain-Driven Design — `/2017/09/07/domain-driven-design/`
2. Ports & Adapters Architecture — `/2017/09/14/ports-adapters-architecture/`
3. Onion Architecture — `/2017/09/21/onion-architecture/`
4. Clean Architecture: standing on the shoulders of giants — `/2017/09/28/clean-architecture-standing-on-the-shoulders-of-giants/`
5. Event-Driven Architecture — `/2017/10/05/event-driven-architecture/`
6. From CQS to CQRS — `/2017/10/19/from-cqs-to-cqrs/`
7. Service Oriented Architecture (SOA) — `/2017/11/09/service-oriented-architecture-soa/`
8. **Explicit Architecture #01 — DDD, Hexagonal, Onion, Clean, CQRS… how I put it all together** — `/2017/11/16/explicit-architecture-01-ddd-hexagonal-onion-clean-cqrs-how-i-put-it-all-together/`
9. More than concentric layers — `/2018/07/07/more-than-concentric-layers/`
10. Reflecting architecture and domain in code — `/2019/06/05/reflecting-architecture-and-domain-in-code/`

Reference implementations: `hgraca/explicit-architecture-php` (Symfony Demo fork), `hgraca/explicit-architecture-reactjs`.
