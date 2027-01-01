Esegui sempre dalla cartella radice del progetto (`{{ProjectName}}/`):

```bash
dotnet build src/{{ProjectName}}.sln
dotnet test src/{{ProjectName}}.sln
{{RunCommands}}```

La build compila tutto; i test coprono il Core e l'architettura.
Requisiti: .NET SDK 8 o superiore. Al primo build serve accesso a nuget.org per scaricare i pacchetti.