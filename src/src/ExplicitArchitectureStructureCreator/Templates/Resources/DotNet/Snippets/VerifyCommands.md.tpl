Esegui dalla radice del progetto e riporta l'esito:

```bash
dotnet build src/{{ProjectName}}.sln
dotnet test src/{{ProjectName}}.sln
```

- I test in `tests/{{ProjectName}}.Architecture.Tests` verificano: Core che non dipende da Infrastructure/UI/framework,
  Domain che non dipende da Application/Port, componenti che non dipendono tra loro, Shared Kernel indipendente, naming dei ruoli.
- Controlla anche che nessun `.csproj` del Core abbia ottenuto nuovi `ProjectReference` o `PackageReference`.