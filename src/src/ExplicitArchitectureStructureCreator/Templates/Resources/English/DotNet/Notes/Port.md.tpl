## .NET notes

- Namespace: `{{ProjectName}}.Core.Port.<Tool>`; interface `public interface I<Capacità>`.
- Register the adapter in `{{ProjectName}}.Infrastructure/InfrastructureServiceCollectionExtensions.cs`
  (`services.AddSingleton<{{SampleClockPortName}}, {{SampleClockAdapterName}}>()` or `AddScoped` if the adapter has per-request state).
- For tests, create a fake in `tests/{{ProjectName}}.Core.Tests/Fakes/Fake<Capacità>.cs` (no mocking library needed).
