## Regole specifiche .NET

- **Progetti e riferimenti** (non aggiungere `ProjectReference` diversi da questi senza un ADR):

  | Progetto | Può referenziare |
  |----------|------------------|
  | `lib/DotNetExtensions` | nulla (pacchetti: MediatR, EF Core, Scrutor, `Microsoft.Extensions.DependencyInjection.Abstractions`) |
  | `src/{{ProjectName}}.Core` | `DotNetExtensions` |
  | `src/{{ProjectName}}.Infrastructure` | `Core` (e, tramite esso, `DotNetExtensions`) |
  | `src/user-interface/*` | `Core`, `Infrastructure` (usato solo nel composition root `Program.cs`) |
  | `tests/*` | i progetti che testano |

- **Namespace = percorso delle cartelle** (es. `{{ProjectName}}.Core.Component.{{SampleName}}Component.Domain.{{SampleName}}Aggregate`).
- Classi `sealed` di default; `public` solo ciò che serve fuori dal progetto.
- Identificatori tipizzati come `sealed record class {{SampleIdentifierName}} : AbstractGuid` nello Shared Kernel (il valore è `Id.Id`).
- **MediatR 12.x** e le classi base DDD sono in `lib/DotNetExtensions` (vedi il suo `CLAUDE.md`): command/query ereditano da
  `AbstractCommandEvent<TResult>` / `AbstractQueryEvent<TResult>`, gli handler da `AbstractCommandEventHandler<,>` / `AbstractQueryEventHandler<,>`,
  gli eventi di dominio da `AbstractDomainEvent` e i listener da `AbstractDomainEventHandler<>`.
  **Gli handler sono registrati automaticamente** (`AddCqrsMediator`): non serve toccare il composition root per un nuovo caso d'uso.
- Non aggiornare MediatR alla versione 13 o successive (licenza commerciale) senza un ADR.
- Le port e gli adapter invece si registrano in `src/{{ProjectName}}.Infrastructure/InfrastructureServiceCollectionExtensions.cs`.
- Metodi asincroni con `CancellationToken` come ultimo parametro; nomi modificabili con parole intere nella lingua {{CodeLanguage}}. Conserva `Async` solo nei nomi imposti da API/interfacce/override o contratti tecnici invarianti, non come esenzione generica.
- Lo stile del codice è definito in `.editorconfig`: rispettalo.