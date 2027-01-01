## Note .NET

| Progetto                               | Contenuto                                              |
|----------------------------------------|--------------------------------------------------------|
| `{{ProjectName}}.Core.Tests`           | test di dominio e di handler, fake delle port in `Fakes/` |
| `{{ProjectName}}.Architecture.Tests`   | regole di dipendenza con NetArchTest                   |

- Framework: **MSTest** (`[TestClass]`, `[TestMethod]`). Nessuna libreria di mocking: si usano fake scritti a mano.
- Classe di test: `<Soggetto>Test`; metodo: `<Metodo>_<Scenario>_<RisultatoAtteso>` (es. `Create_WithEmptyTitle_ThrowsDomainException`).
- Quando aggiungi un componente, i test architetturali lo scoprono da soli dal namespace: non serve modificarli.
- Esecuzione: `dotnet test src/{{ProjectName}}.sln`.