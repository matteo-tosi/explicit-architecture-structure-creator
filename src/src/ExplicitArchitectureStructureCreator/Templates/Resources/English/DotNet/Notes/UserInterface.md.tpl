## .NET notes

In this project the folder is named `user-interface/` and contains one project per UI:

{{UserInterfaceList}}

- Each UI's `Program.cs` is its **composition root**: calls `services.AddCqrsMediator(CoreAssembly.Assembly)` and `services.AddInfrastructure()`.
- Controllers and CLI commands depend **only** on `ICqrsEventPublisher` (and their channel's DTOs), never on repositories or adapters.
- Controllers grouped by component: `Controllers/<Nome>Component/<Nome>Controller.cs`.
- HTTP DTOs (`<Azione>Request`, `<Azione>Response`) are alongside their controller.
- `DomainException` becomes `400 Bad Request`, `AggregateNotFoundException` becomes `404 Not Found` (centralized handling in `Program.cs`).
