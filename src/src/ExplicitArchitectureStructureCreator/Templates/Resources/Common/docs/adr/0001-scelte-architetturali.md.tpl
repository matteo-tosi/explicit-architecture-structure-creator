# 0001 — Scelte architetturali di base

- **Stato**: accettata
- **Data**: {{Date}}

## Contesto

L'Explicit Architecture ([`docs/architettura/EXPLICIT_ARCHITECTURE.md`](../architettura/EXPLICIT_ARCHITECTURE.md))
lascia volutamente aperte alcune scelte. Per avere un progetto coerente e comprensibile anche da chi è alle prime armi,
{{ProjectName}} le fissa qui. Cambiarle richiede un nuovo ADR.

## Decisioni

1. **Monolite modulare.** Un solo deployable, diviso in componenti (bounded context) disaccoppiati. Niente microservizi finché non c'è un bisogno concreto.
2. **CQRS con bus in-process.** Ogni caso d'uso è un Command o una Query inviato a un bus; il bus instrada al relativo Handler.
   {{BusDecision}}
3. **L'Handler contiene il caso d'uso.** Non si creano Application Service separati; si estraggono solo se la stessa orchestrazione
   serve a più handler.
4. **Eventi tra componenti nello Shared Kernel.** ID tipizzati ed eventi di dominio che attraversano i confini stanno in
   `SharedKernel/Component/<Nome>Component/`. Il componente ricevente li ascolta con un Listener. Negli eventi solo ID, value object e tipi semplici.
5. **Repository per aggregato come port di scrittura** (`I<Aggregato>Repository` in `Application/Repository/` del componente) e
   **port di lettura dedicate** (`I<Aggregato>Query` in `Application/Query/`). Non si astrae l'ORM: si astrae il repository.
6. **Gli eventi di dominio sono registrati dall'aggregato e pubblicati dal repository** dopo il salvataggio.
7. **Port verso tool tecnici condivisi** in `Core/Port/<Tool>/`, adapter in `Infrastructure/<Tool>/<Vendor>/`.
8. **Nomi di cartella:** `Component/` (singolare) per i componenti.
9. **Le regole di dipendenza sono verificate da test automatici** che girano insieme agli altri test.
   {{EnforcementDecision}}

## Conseguenze

- La struttura è prevedibile: per ogni caso d'uso esiste un solo posto dove cercarlo.
- Aggiungere un canale (CLI, API, job) non richiede di toccare il Core.
- C'è più "cerimonia" (command + handler + result per ogni caso d'uso): è il prezzo della prevedibilità.
- Le comunicazioni tra componenti sono asincrone a livello logico: un componente non può contare sul risultato immediato di un altro.
