## .NET notes

- Identifiers: `public sealed record class {{SampleIdentifierName}} : AbstractGuid` with constructors `()`, `(Guid)`, `(string)`.
- Events: `public sealed class <Fatto>DomainEvent : AbstractDomainEvent` with `{ get; }` properties set by the constructor.
- Namespaces: `{{ProjectName}}.Core.SharedKernel.Component.<Nome>Component...` and `{{ProjectName}}.Core.SharedKernel.ValueObject`.
- An architectural test verifies that Shared Kernel does not depend on `{{ProjectName}}.Core.Component`.
