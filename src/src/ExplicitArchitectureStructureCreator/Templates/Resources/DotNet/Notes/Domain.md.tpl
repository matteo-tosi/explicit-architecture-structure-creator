## Note .NET

- L'aggregate root eredita da `AbstractAggregateRoot<{{SampleIdentifierName}}>` (`DotNetExtensions.DomainAbstraction.Entity`).
- Costruttore `private`; creazione tramite metodo statico che esprime l'intento (`{{SampleName}}.{{SampleCreateMethodName}}(...)`) e registra l'evento con `AddDomainEvent(...)`
  (l'evento eredita da `AbstractDomainEvent`).
- Proprietà con `private set`; collezioni esposte come `IReadOnlyCollection<T>`.
- Violazioni delle regole → `DomainException` con messaggio chiaro nella lingua {{CodeLanguage}}.
- Value object come `sealed record` che si valida nel costruttore.
- Il tempo arriva come parametro `DateTime` dal chiamante: usa un nome descrittivo per intero nella lingua {{CodeLanguage}}, non abbreviazioni come `Utc`. Il dominio non legge l'orologio.