Run from the project root and report the outcome:

```bash
dotnet build src/{{ProjectName}}.sln
dotnet test src/{{ProjectName}}.sln
```

- Tests in `tests/{{ProjectName}}.Architecture.Tests` verify: Core has no Infrastructure/UI/framework dependencies,
  Domain has no Application/Port dependencies, components do not depend on one another, Shared Kernel independence, role naming.
- Also check that no Core `.csproj` has acquired new `ProjectReference` or `PackageReference` entries.
