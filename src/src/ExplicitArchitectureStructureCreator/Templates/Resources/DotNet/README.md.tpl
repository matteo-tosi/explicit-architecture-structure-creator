# {{ProjectName}}

Progetto .NET 8 strutturato secondo l'**Explicit Architecture** e predisposto per lo sviluppo con **Claude Code**.

## Avvio rapido

```bash
dotnet build src/{{ProjectName}}.sln
dotnet test src/{{ProjectName}}.sln
{{RunCommands}}```

## Da dove iniziare

1. Leggi [`CLAUDE.md`](CLAUDE.md): regole e mappa del progetto (le legge anche Claude Code).
2. Leggi [`docs/adr/0001-scelte-architetturali.md`](docs/adr/0001-scelte-architetturali.md).
3. Compila [`docs/LINGUAGGIO_UBIQUO.md`](docs/LINGUAGGIO_UBIQUO.md) e la scheda `CLAUDE.md` di ogni componente.
4. Avvia `claude` nella cartella del progetto e usa i comandi guidati:
   `/nuovo-componente`, `/nuovo-caso-uso`, `/nuova-porta`, `/nuovo-evento`, `/verifica-architettura`.
{{SampleReadme}}
