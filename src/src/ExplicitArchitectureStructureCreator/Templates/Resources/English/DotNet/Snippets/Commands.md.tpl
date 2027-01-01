Always run from the project root (`{{ProjectName}}/`):

```bash
dotnet build src/{{ProjectName}}.sln
dotnet test src/{{ProjectName}}.sln
{{RunCommands}}```

The build compiles everything; tests cover Core and architecture.
Requirements: .NET SDK 8 or later. The first build needs access to nuget.org to download packages.
