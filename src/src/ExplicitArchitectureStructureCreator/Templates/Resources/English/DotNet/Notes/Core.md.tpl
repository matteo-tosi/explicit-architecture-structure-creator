## .NET notes

- `{{ProjectName}}.Core.csproj` references **only** `DotNetExtensions`, with **no** `PackageReference`.
  Do not add NuGet packages here: if a library is needed, create a port and use it in Infrastructure.
- Forbidden in Core: `Microsoft.AspNetCore.*`, `Microsoft.EntityFrameworkCore.*`, `System.Net.Http`, `System.IO` for file access,
  `DateTime.Now`/`DateTime.UtcNow` (use the `{{SampleClockPortName}}` port), `Console`, `Environment`, concrete loggers.
- `CoreAssembly.cs` supports architectural tests and automatic handler registration: do not move it.
