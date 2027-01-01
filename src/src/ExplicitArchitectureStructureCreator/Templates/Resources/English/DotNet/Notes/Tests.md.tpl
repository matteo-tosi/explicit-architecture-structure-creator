## .NET notes

| Project | Contents |
|---------|----------|
| `{{ProjectName}}.Core.Tests` | domain and handler tests, port fakes in `Fakes/` |
| `{{ProjectName}}.Architecture.Tests` | dependency rules using NetArchTest |

- Framework: **MSTest** (`[TestClass]`, `[TestMethod]`). No mocking library: use handwritten fakes.
- Test class: `<Soggetto>Test`; method: `<Metodo>_<Scenario>_<RisultatoAtteso>` (e.g. `Create_WithEmptyTitle_ThrowsDomainException`).
- When adding a component, architectural tests discover it automatically from its namespace: no changes to the tests are needed.
- Run: `dotnet test src/{{ProjectName}}.sln`.
