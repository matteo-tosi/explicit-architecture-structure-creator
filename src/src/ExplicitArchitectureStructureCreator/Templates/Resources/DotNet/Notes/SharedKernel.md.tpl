## Note .NET

- ID: `public sealed record class {{SampleIdentifierName}} : AbstractGuid` con i costruttori `()`, `(Guid)`, `(string)`.
- Eventi: `public sealed class <Fatto>DomainEvent : AbstractDomainEvent` con proprietà `{ get; }` impostate dal costruttore.
- Namespace: `{{ProjectName}}.Core.SharedKernel.Component.<Nome>Component...` e `{{ProjectName}}.Core.SharedKernel.ValueObject`.
- Un test architetturale verifica che lo Shared Kernel non dipenda da `{{ProjectName}}.Core.Component`.