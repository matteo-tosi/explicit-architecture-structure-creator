## .NET notes

- The aggregate root derives from `AbstractAggregateRoot<{{SampleIdentifierName}}>` (`DotNetExtensions.DomainAbstraction.Entity`).
- `private` constructor; creation through an intent-expressing static method (`{{SampleName}}.{{SampleCreateMethodName}}(...)`) that records the event with `AddDomainEvent(...)`
  (the event derives from `AbstractDomainEvent`).
- Properties with `private set`; collections exposed as `IReadOnlyCollection<T>`.
- Rule violations → `DomainException` with a clear message in {{CodeLanguage}}.
- Value objects as `sealed record` types validating themselves in the constructor.
- Time is passed as a `DateTime` parameter by the caller: use a descriptive whole-word name in {{CodeLanguage}}, not abbreviations such as `Utc`. The domain does not read the clock.
