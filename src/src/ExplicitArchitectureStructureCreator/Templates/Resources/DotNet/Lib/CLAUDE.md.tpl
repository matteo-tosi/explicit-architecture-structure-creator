# DotNetExtensions — regole

Libreria di **language extension**: mattoni DDD e CQRS che "dovrebbero far parte del linguaggio".
È generica: **non conosce {{ProjectName}}** e non contiene nulla di dominio.

## Contenuto

| Cartella                          | Tipi                                                                   |
|-----------------------------------|------------------------------------------------------------------------|
| `DomainAbstraction/Entity`        | `AbstractEntity` (registra gli eventi di dominio), `AbstractAggregateRoot<TKey>`, `IAggregateRoot` |
| `DomainAbstraction/Identity`      | `AbstractGuid`: base per gli ID tipizzati                              |
| `DomainAbstraction/Enumeration`   | `AbstractEnumeration<TEnumeration, TValue>`: enumerazioni con comportamento |
| `DomainAbstraction/Event`         | `AbstractEventBase` (id e data) e, in `Cqrs/` e `Domain/`, le basi di command, query, evento di dominio e dei relativi handler |
| `DomainAbstraction/Exception`     | `DomainException`, `AggregateNotFoundException`                        |
| `DomainAbstraction/Repository`    | `IRepository<TAggregateRoot, TKey>` (contratto delle port di scrittura) e `AbstractRepository` (base EF Core, solo per gli adapter) |
| `Mediator/Cqrs`                   | `ICommandEvent<T>`, `IQueryEvent<T>`, i loro handler, `ICqrsEventPublisher` (basato su **MediatR**) |
| `Mediator/Domain`                 | `IDomainEvent`, `IDomainEventHandler<T>`, `IDomainEventPublisher`      |
| `Mediator/DiRegisterHelper`       | `AddCqrsMediator(assembly)`: registra MediatR e tutti gli handler per convenzione (Scrutor); `DiRegisterHelper` per registrazioni singole |
| `Pagination`, `LinqExtensions`    | Paginazione di `IQueryable` e utilità LINQ                             |

## Come si usa

- **Command/Query**: `sealed class` che eredita da `AbstractCommandEvent<TResult>` / `AbstractQueryEvent<TResult>`.
- **Handler**: `sealed class` che eredita da `AbstractCommandEventHandler<,>` / `AbstractQueryEventHandler<,>` e implementa `Handle(...)`.
- **Evento di dominio**: eredita da `AbstractDomainEvent`; il **listener** da `AbstractDomainEventHandler<TEvento>`.
- **Avvio di un caso d'uso**: i driving adapter ricevono `ICqrsEventPublisher` e chiamano `Send(...)`.
- **Registrazione**: `services.AddCqrsMediator(CoreAssembly.Assembly)` nel composition root; un nuovo handler non richiede altre modifiche.

## Regole

- Modificala **solo** per aggiungere mattoni generici riusabili in qualunque progetto. Mai logica di {{ProjectName}}.
- `AbstractRepository` usa EF Core: si estende solo in `Infrastructure`. Il Core non deve mai referenziare `Microsoft.EntityFrameworkCore` (lo verifica il test architetturale).
- **MediatR resta alla versione 12.x**: dalla 13 la licenza è commerciale. Cambiarla richiede un ADR.
- Ogni modifica qui impatta tutto il progetto: avvisa l'utente e fai girare tutti i test.
- Cross-cutting concern come validazione o transazioni si aggiungono come **pipeline behavior** di MediatR, con un ADR.
- Codice in **{{CodeLanguage}}**, commenti in **{{CommentsLanguage}}**, questo file e la prosa documentale in **{{AiDocumentationLanguage}}**. I contratti tecnici di `DotNetExtensions` restano invarianti; i nomi interni modificabili usano parole intere, niente abbreviazioni. Sole eccezioni per API/contratti tecnici invarianti, nessuna esenzione generica per acronimi.
