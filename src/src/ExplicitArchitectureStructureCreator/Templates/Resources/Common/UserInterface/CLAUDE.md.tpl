# User Interface — regole

Qui vivono i **driving (primary) adapter**: tutto ciò che **avvia** un caso d'uso del Core
(API REST, comandi CLI, siti web, webhook, job schedulati).

## Struttura

Prima si separa per **meccanismo di consegna**, poi per singola UI se serve:

```
UserInterface/
├── Api/<NomeApi>/        ← REST, GraphQL, webhook
├── Cli/                  ← comandi da terminale
└── Website/<NomeSito>/   ← siti utente, admin, ...
```

## Regole

- Un driving adapter fa **solo** questo:
  1. legge e valida **il formato** dell'input (campi obbligatori, tipi) — non le regole di business;
  2. costruisce un **Command** o una **Query**;
  3. lo invia al bus;
  4. trasforma il Result nella risposta del canale (JSON, testo, view model).
- **Nessuna logica di business**, nessun accesso diretto a repository, DB o adapter di Infrastructure.
- I DTO del canale (request/response HTTP) sono separati da command/query e dalle entità.
- Lo stesso caso d'uso può essere esposto da più UI: **non duplicare** la logica, crea un altro adapter che invia lo stesso command.
- Il **composition root** (registrazione delle dipendenze, scelta degli adapter) sta qui, nel punto d'avvio dell'applicazione: è l'unico posto che conosce sia Core sia Infrastructure.

{{StackNotes}}
