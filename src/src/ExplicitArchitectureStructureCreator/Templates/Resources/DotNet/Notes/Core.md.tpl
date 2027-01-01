## Note .NET

- `{{ProjectName}}.Core.csproj` referenzia **solo** `DotNetExtensions` e **nessun** `PackageReference`.
  Non aggiungere pacchetti NuGet qui: se serve una libreria, crea una port e usala in Infrastructure.
- Vietati nel Core: `Microsoft.AspNetCore.*`, `Microsoft.EntityFrameworkCore.*`, `System.Net.Http`, `System.IO` per accedere a file,
  `DateTime.Now`/`DateTime.UtcNow` (usa la port `{{SampleClockPortName}}`), `Console`, `Environment`, logger concreti.
- `CoreAssembly.cs` serve ai test architetturali e alla registrazione automatica degli handler: non spostarlo.