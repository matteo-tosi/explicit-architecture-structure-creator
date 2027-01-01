## Note .NET

In questo progetto la cartella si chiama `user-interface/` e contiene un progetto per ogni UI:

{{UserInterfaceList}}

- Il `Program.cs` di ogni UI è il **composition root**: chiama `services.AddCqrsMediator(CoreAssembly.Assembly)` e `services.AddInfrastructure()`.
- Controller e comandi CLI dipendono **solo** da `ICqrsEventPublisher` (e dai DTO del proprio canale), mai da repository o adapter.
- Controller raggruppati per componente: `Controllers/<Nome>Component/<Nome>Controller.cs`.
- I DTO HTTP (`<Azione>Request`, `<Azione>Response`) stanno accanto al controller che li usa.
- Le `DomainException` diventano `400 Bad Request`, le `AggregateNotFoundException` `404 Not Found` (gestione centralizzata in `Program.cs`).