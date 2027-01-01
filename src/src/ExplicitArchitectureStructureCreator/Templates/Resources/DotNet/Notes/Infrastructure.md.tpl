## Note .NET

- La cartella di persistenza rispecchia il Core: `Persistence/<Vendor>/Component/<Nome>Component/<Aggregato>Aggregate/`.
- `Persistence/InMemory` è l'adapter di sviluppo: i dati si perdono al riavvio. Per un DB reale aggiungi
  `Persistence/EfCore/...` (chiedi conferma prima di aggiungere i pacchetti EF Core) e cambia la registrazione nel DI.
- Il repository, dopo il salvataggio, pubblica gli eventi con `IDomainEventPublisher` e chiama `ClearDomainEvents()`.
  Con EF Core estendi `AbstractRepository<TAggregateRoot, TKey>` di `DotNetExtensions`, che lo fa già in `SaveAsync`.
- Tutte le registrazioni di adapter stanno in `InfrastructureServiceCollectionExtensions.AddInfrastructure()`.
- Le classi adapter sono `internal sealed` quando possibile: fuori dall'Infrastructure si usano solo tramite la port.