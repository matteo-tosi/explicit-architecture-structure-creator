# {{ProjectName}}

**Language-independent** project structure following **Explicit Architecture**, prepared for **Claude Code**.

## First steps

1. Choose the stack (PHP, TypeScript, Python, frontend...) and record it in a new ADR (`docs/adr/0002-...md`).
2. Configure architectural checks following [`docs/architettura/ENFORCEMENT.md`](docs/architettura/ENFORCEMENT.md).
3. Complete the **Commands** section of [`CLAUDE.md`](CLAUDE.md) (build, test, run).
4. Complete [`docs/LINGUAGGIO_UBIQUO.md`](docs/LINGUAGGIO_UBIQUO.md) and every component's `CLAUDE.md` card.
5. Start `claude` in the project folder and use the guided commands:
   `/nuovo-componente`, `/nuovo-caso-uso`, `/nuova-porta`, `/nuovo-evento`, `/verifica-architettura`.

Empty folders contain a `.gitkeep` file so they can be versioned: remove it when the folder contains code.
