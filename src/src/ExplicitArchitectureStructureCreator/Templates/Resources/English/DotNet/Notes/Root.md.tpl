## .NET-specific rules

- **Projects and references** (do not add other `ProjectReference` entries without an ADR):

  | Project | May reference |
  |---------|---------------|
  | `lib/DotNetExtensions` | nothing (packages: MediatR, EF Core, Scrutor, `Microsoft.Extensions.DependencyInjection.Abstractions`) |
  | `src/{{ProjectName}}.Core` | `DotNetExtensions` |
  | `src/{{ProjectName}}.Infrastructure` | `Core` (and, through it, `DotNetExtensions`) |
  | `src/user-interface/*` | `Core`, `Infrastructure` (used only in the `Program.cs` composition root) |
  | `tests/*` | the projects under test |

- **Namespace = folder path** (e.g. `{{ProjectName}}.Core.Component.{{SampleName}}Component.Domain.{{SampleName}}Aggregate`).
- Classes `sealed` by default; `public` only when needed outside the project.
- Typed identifiers as `sealed record class {{SampleIdentifierName}} : AbstractGuid` in Shared Kernel (the value is `Id.Id`).
- **MediatR 12.x** and DDD base classes are in `lib/DotNetExtensions` (see its `CLAUDE.md`): commands/queries derive from
  `AbstractCommandEvent<TResult>` / `AbstractQueryEvent<TResult>`, handlers from `AbstractCommandEventHandler<,>` / `AbstractQueryEventHandler<,>`,
  domain events from `AbstractDomainEvent` and listeners from `AbstractDomainEventHandler<>`.
  **Handlers are registered automatically** (`AddCqrsMediator`): no composition-root change is needed for a new use case.
- Do not upgrade MediatR to version 13 or later (commercial license) without an ADR.
- Ports and adapters are instead registered in `src/{{ProjectName}}.Infrastructure/InfrastructureServiceCollectionExtensions.cs`.
- Asynchronous methods take `CancellationToken` as the last parameter; modifiable names use whole words in {{CodeLanguage}}. Preserve `Async` only in names imposed by APIs/interfaces/overrides or invariant technical contracts, not as a blanket exemption.
- Code style is defined in `.editorconfig`: follow it.
