# Standard di formattazione — frontend Blazor

Il frontend di {{ProjectName}} è scritto in **Blazor**. Valgono le regole del backend C# (`docs/standard/`, `.editorconfig`)
più queste per i file `.razor`.

## Strumento e verifica

```bash
dotnet format --verify-no-changes
```

## Regole chiave

- Un componente per file `.razor`, nome in `PascalCase` e **sostantivo** (`HiveList.razor`); le pagine routabili stanno in `Pages/`.
- Logica non banale in un file code-behind `Nome.razor.cs` (classe `partial`) invece che in un blocco `@code` lungo.
- Parametri con `[Parameter]` pubblici in `PascalCase`; eventi `EventCallback` con prefisso `On` (`OnSaved`).
- Niente logica di business nei componenti: i componenti sono **driving adapter** e parlano solo con i servizi/porte del Core.
- Chiamate HTTP verso il backend in un client dedicato (driven adapter), mai direttamente nel componente.
- Stili in file `.razor.css` isolati; niente stili inline salvo valori dinamici.
- Testi visibili all'utente in file di risorse, non scritti nel markup.

## Controlli per Claude Code

1. Esegui `dotnet format --verify-no-changes` prima di consegnare.
2. Commenti in {{CommentsLanguage}} e nomi modificabili in {{CodeLanguage}}, anche nei file `.razor`; prosa documentale in {{AiDocumentationLanguage}} (vedi `LINGUA_CODICE_E_DOCUMENTAZIONE.md`).
