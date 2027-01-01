# {{ProjectName}}

.NET 8 project structured according to **Explicit Architecture**, prepared for development with **Claude Code**.

## Quick start

```bash
dotnet build src/{{ProjectName}}.sln
dotnet test src/{{ProjectName}}.sln
{{RunCommands}}```

## Where to start

1. Read [`CLAUDE.md`](CLAUDE.md): project rules and map (Claude Code reads them too).
2. Read [`docs/adr/0001-scelte-architetturali.md`](docs/adr/0001-scelte-architetturali.md).
3. Complete [`docs/LINGUAGGIO_UBIQUO.md`](docs/LINGUAGGIO_UBIQUO.md) and every component's `CLAUDE.md` card.
4. Start `claude` in the project folder and use the guided commands:
   `/nuovo-componente`, `/nuovo-caso-uso`, `/nuova-porta`, `/nuovo-evento`, `/verifica-architettura`.
{{SampleReadme}}
