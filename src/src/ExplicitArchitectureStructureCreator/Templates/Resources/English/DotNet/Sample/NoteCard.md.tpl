# {{SampleName}}Component — bounded context card (EXAMPLE)

> **Sample component** generated to demonstrate a complete architectural use case. Study it, copy its structure,
> then remove it when no longer needed (`{{SampleName}}Component` folders in Core, SharedKernel, Infrastructure, user-interface and tests,
> plus registrations in `InfrastructureServiceCollectionExtensions` and the CLI's `Program.cs`).

## Purpose

Manage text notes with a title. This component exclusively owns note data.

## Component ubiquitous language

| Term | Meaning |
|------|---------|
| Note | `{{SampleName}}`: a note with a mandatory title (maximum 100 characters) and free-form text |

## Aggregates

| Aggregate | Main invariants |
|-----------|-----------------|
| `{{SampleName}}` | non-empty title, at most 100 characters |

## Use cases

| Type | Name | Description |
|------|------|-------------|
| Command | `{{CreateSampleName}}Command` | creates a note, returns its identifier |
| Query | `{{GetSampleName}}Query` | reads a note by identifier |

## Events

| Direction | Event | Notes |
|-----------|-------|-------|
| Emits | `{{SampleCreatedName}}DomainEvent` | listened to by `{{SampleCreatedName}}Listener` (notification through the `{{SampleNotifierPortName}}` port) |

## Complete request path (read in this order)

1. `user-interface/{{ProjectName}}.Web.Api/Controllers/{{SampleName}}Component/{{SampleName}}Controller.cs` — driving adapter
2. `Application/Command/{{CreateSampleName}}/{{CreateSampleName}}CommandHandler.cs` — use case
3. `Domain/{{SampleName}}Aggregate/{{SampleName}}.cs` — business rules and event
4. `Application/Repository/I{{SampleName}}Repository.cs` — write port
5. `{{ProjectName}}.Infrastructure/Persistence/InMemory/Component/{{SampleName}}Component/{{SampleName}}Aggregate/InMemory{{SampleName}}Repository.cs` — driven adapter
6. `Application/Listener/{{SampleCreatedName}}Listener.cs` — event reaction
7. `tests/{{ProjectName}}.Core.Tests/Component/{{SampleName}}Component/` — testing examples
