# DotNetExtensions — rules

**Language extension** library: DDD and CQRS building blocks that "should be part of the language".
It is generic: **it does not know {{ProjectName}}** and contains nothing domain-specific.

## Contents

| Folder | Types |
|--------|-------|
| `DomainAbstraction/Entity` | `AbstractEntity` (records domain events), `AbstractAggregateRoot<TKey>`, `IAggregateRoot` |
| `DomainAbstraction/Identity` | `AbstractGuid`: base for typed identifiers |
| `DomainAbstraction/Enumeration` | `AbstractEnumeration<TEnumeration, TValue>`: enumerations with behavior |
| `DomainAbstraction/Event` | `AbstractEventBase` (identifier and date) and, in `Cqrs/` and `Domain/`, base classes for commands, queries, domain events and their handlers |
| `DomainAbstraction/Exception` | `DomainException`, `AggregateNotFoundException` |
| `DomainAbstraction/Repository` | `IRepository<TAggregateRoot, TKey>` (write-port contract) and `AbstractRepository` (EF Core base, for adapters only) |
| `Mediator/Cqrs` | `ICommandEvent<T>`, `IQueryEvent<T>`, their handlers, `ICqrsEventPublisher` (based on **MediatR**) |
| `Mediator/Domain` | `IDomainEvent`, `IDomainEventHandler<T>`, `IDomainEventPublisher` |
| `Mediator/DiRegisterHelper` | `AddCqrsMediator(assembly)`: registers MediatR and all handlers by convention (Scrutor); `DiRegisterHelper` for individual registrations |
| `Pagination`, `LinqExtensions` | `IQueryable` pagination and LINQ utilities |

## Usage

- **Command/Query**: `sealed class` deriving from `AbstractCommandEvent<TResult>` / `AbstractQueryEvent<TResult>`.
- **Handler**: `sealed class` deriving from `AbstractCommandEventHandler<,>` / `AbstractQueryEventHandler<,>` and implementing `Handle(...)`.
- **Domain event**: derives from `AbstractDomainEvent`; its **listener** from `AbstractDomainEventHandler<TEvento>`.
- **Starting a use case**: driving adapters receive `ICqrsEventPublisher` and call `Send(...)`.
- **Registration**: `services.AddCqrsMediator(CoreAssembly.Assembly)` in the composition root; a new handler requires no other changes.

## Rules

- Modify it **only** to add generic building blocks reusable in any project. Never {{ProjectName}} logic.
- `AbstractRepository` uses EF Core: extend it only in `Infrastructure`. Core must never reference `Microsoft.EntityFrameworkCore` (verified by the architectural test).
- **MediatR stays at version 12.x**: from version 13, its license is commercial. Changing it requires an ADR.
- Every change here affects the whole project: warn the user and run all tests.
- Add cross-cutting concerns such as validation or transactions as MediatR **pipeline behaviors**, with an ADR.
- Code in **{{CodeLanguage}}**, comments in **{{CommentsLanguage}}**, this file and documentation prose in **{{AiDocumentationLanguage}}**. `DotNetExtensions` technical contracts remain invariant; modifiable internal names use whole words without abbreviations. Only invariant API/technical-contract exceptions, no blanket acronym exemption.
