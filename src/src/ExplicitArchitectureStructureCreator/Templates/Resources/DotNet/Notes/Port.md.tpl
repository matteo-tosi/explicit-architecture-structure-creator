## Note .NET

- Namespace: `{{ProjectName}}.Core.Port.<Tool>`; interfaccia `public interface I<Capacità>`.
- Registra l'adapter in `{{ProjectName}}.Infrastructure/InfrastructureServiceCollectionExtensions.cs`
  (`services.AddSingleton<{{SampleClockPortName}}, {{SampleClockAdapterName}}>()` o `AddScoped` se l'adapter ha stato per richiesta).
- Per i test crea un fake in `tests/{{ProjectName}}.Core.Tests/Fakes/Fake<Capacità>.cs` (nessuna libreria di mocking necessaria).