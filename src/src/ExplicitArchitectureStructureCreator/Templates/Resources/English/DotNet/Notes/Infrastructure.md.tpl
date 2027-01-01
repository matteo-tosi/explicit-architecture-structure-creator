## .NET notes

- The persistence folder mirrors Core: `Persistence/<Vendor>/Component/<Nome>Component/<Aggregato>Aggregate/`.
- `Persistence/InMemory` is the development adapter: data is lost on restart. For a real database, add
  `Persistence/EfCore/...` (ask before adding EF Core packages) and change dependency-injection registration.
- After saving, the repository publishes events with `IDomainEventPublisher` and calls `ClearDomainEvents()`.
  With EF Core, extend `AbstractRepository<TAggregateRoot, TKey>` from `DotNetExtensions`, which already does this in `SaveAsync`.
- All adapter registrations belong in `InfrastructureServiceCollectionExtensions.AddInfrastructure()`.
- Adapter classes are `internal sealed` when possible: outside Infrastructure they are used only through ports.
