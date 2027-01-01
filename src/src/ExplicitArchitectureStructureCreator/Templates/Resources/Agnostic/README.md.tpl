# {{ProjectName}}

Struttura di progetto **indipendente dal linguaggio** secondo l'**Explicit Architecture**, predisposta per **Claude Code**.

## Primi passi

1. Scegli lo stack (PHP, TypeScript, Python, frontend...) e registralo in un nuovo ADR (`docs/adr/0002-...md`).
2. Configura i controlli architetturali seguendo [`docs/architettura/ENFORCEMENT.md`](docs/architettura/ENFORCEMENT.md).
3. Completa la sezione **Comandi** di [`CLAUDE.md`](CLAUDE.md) (build, test, avvio).
4. Compila [`docs/LINGUAGGIO_UBIQUO.md`](docs/LINGUAGGIO_UBIQUO.md) e la scheda `CLAUDE.md` di ogni componente.
5. Avvia `claude` nella cartella del progetto e usa i comandi guidati:
   `/nuovo-componente`, `/nuovo-caso-uso`, `/nuova-porta`, `/nuovo-evento`, `/verifica-architettura`.

Le cartelle vuote contengono un file `.gitkeep` per essere versionate: eliminalo quando la cartella contiene codice.
