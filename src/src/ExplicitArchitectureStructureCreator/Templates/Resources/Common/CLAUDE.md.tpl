# {{ProjectName}} — Istruzioni per Claude Code

Questo progetto segue l'**Explicit Architecture** (Herberto Graça): DDD + Ports & Adapters + Onion/Clean + CQRS.
Queste istruzioni valgono per **tutto** il repository. Ogni cartella importante ha un proprio `CLAUDE.md` con regole
più specifiche: **leggi sempre il `CLAUDE.md` della cartella in cui stai lavorando** (e quelli delle cartelle padre).

Chi lavora su questo progetto può essere alle prime armi: quando proponi una modifica **spiega in una frase dove la metti e perché**
(es. "metto la regola di sconto nell'entità `Order` perché è logica di dominio").

## Regole d'oro (non negoziabili)

1. **Le dipendenze puntano verso il centro.** `UserInterface` → `Core` ← `Infrastructure`. Il Core non conosce né la UI né l'Infrastructure.
2. **La logica di business sta nel Domain** (entità, value object, domain service). Mai in controller, comandi CLI, view o adapter.
3. **L'Application layer orchestra, non decide**: carica dal repository, chiama il dominio, salva, pubblica eventi.
4. **Un componente non conosce un altro componente**, nemmeno le sue interfacce. Si comunica solo tramite **eventi e tipi dello Shared Kernel**.
5. **Ogni tool esterno passa da una port** (interfaccia nel Core modellata sui bisogni del Core) e da un **adapter** in Infrastructure.
6. **CQS**: i command cambiano stato e restituiscono al massimo un esito/ID; le query leggono e non cambiano nulla.
7. **Nomi = linguaggio del dominio** (vedi `docs/LINGUAGGIO_UBIQUO.md`) + ruolo architetturale (`{{CreateSampleName}}Command`, `I{{SampleName}}Repository`). Usa **parole intere, mai abbreviazioni**, anche per indici, variabili temporanee, file e segmenti di namespace/cartella. Sole eccezioni: keyword, API/framework e contratti tecnici invarianti documentati; nessuna esenzione generica per acronimi.
8. **Niente cartelle/pacchetti `Utils`, `Helpers`, `Common`, `Manager`.** Ogni cosa ha un posto e un ruolo.
9. **Non introdurre pattern avanzati** (event sourcing, microservizi, nuovi bus, nuove librerie) senza un bisogno concreto e un nuovo ADR.
10. **Ogni modifica si chiude con build + test verdi**, inclusi i controlli architetturali.

{{Guardrails}}

## Mappa del repository

```
{{ProjectName}}/
├── CLAUDE.md                         ← sei qui: regole globali
├── .claude/commands/                 ← comandi guidati (/nuovo-componente, /nuovo-caso-uso, ...)
├── docs/                             ← documentazione di progetto, SEMPRE aggiornata (regola 12)
│   ├── architettura/                 ← teoria completa, convenzioni di naming
│   ├── adr/                          ← decisioni architetturali (leggi 0001 prima di tutto)
│   ├── business-logic/               ← componenti, regole di dominio, casi d'uso
│   ├── infrastructure/               ← adapter, persistenza, configurazione, integrazioni
│   ├── api-e-interfacce/             ← contratti API/CLI, DTO, errori
│   ├── testing/ · operations/        ← strategia di test · build, CI, rilascio
│   ├── standard/                     ← guardrail: lingua, documentazione, formattazione
│   └── LINGUAGGIO_UBIQUO.md          ← glossario del dominio
├── {{CorePath}}/                     ← APPLICATION CORE (CLAUDE.md)
│   ├── Component/<Nome>Component/    ← un bounded context per cartella
│   │   ├── Application/              ← casi d'uso: command, query, handler, listener, port di persistenza
│   │   └── Domain/                   ← entità, value object, domain service
│   ├── Port/<Tool>/                  ← port verso tool esterni (email, clock, storage, ...)
│   └── SharedKernel/                 ← ID, eventi, value object condivisi tra componenti (MINIMO)
├── {{InfrastructurePath}}/           ← DRIVEN ADAPTER: implementano le port (CLAUDE.md)
├── {{UserInterfacePath}}/            ← DRIVING ADAPTER: API, CLI, web (CLAUDE.md)
└── {{TestsPath}}/                    ← test del core e test architetturali (CLAUDE.md)
```

## Dove metto il codice? (albero decisionale)

| Sto scrivendo...                                         | Va in                                                              |
|----------------------------------------------------------|--------------------------------------------------------------------|
| Una regola di business, un calcolo, un'invariante        | `Component/<X>Component/Domain/` (entità / value object / domain service) |
| Un caso d'uso che modifica dati                          | `Component/<X>Component/Application/Command/<CasoDUso>/`           |
| Un caso d'uso che legge dati                             | `Component/<X>Component/Application/Query/<CasoDUso>/`             |
| La reazione a un evento                                  | `Component/<X>Component/Application/Listener/`                     |
| L'interfaccia di salvataggio/lettura di un aggregato     | `Component/<X>Component/Application/Repository/` e `.../Query/`    |
| L'interfaccia verso un tool esterno usato da più componenti | `Core/Port/<Tool>/`                                             |
| ID, eventi o value object usati da più componenti        | `Core/SharedKernel/`                                               |
| L'implementazione concreta di una port (DB, SMTP, HTTP)  | `Infrastructure/<Tool>/<Vendor>/`                                  |
| Un endpoint, un comando CLI, una pagina                  | `UserInterface/...`                                                |

## Flusso di lavoro richiesto per ogni modifica

1. Leggi il `CLAUDE.md` della cartella interessata e l'ADR `docs/adr/0001-scelte-architetturali.md`.
2. Individua il **componente** coinvolto; se non esiste e serve, usa `/nuovo-componente`.
3. Parti dal **centro**: prima il dominio (con i suoi test), poi l'application layer, poi port/adapter, infine la UI.
4. Usa i comandi guidati: `/nuovo-caso-uso`, `/nuova-porta`, `/nuovo-evento`.
5. Esegui **`/verifica-architettura`** (o i comandi qui sotto) e correggi ogni violazione prima di dichiarare finito.
6. Se hai preso una decisione architetturale nuova, scrivi un ADR in `docs/adr/` partendo da `0000-template.md`.

## Comandi

{{Commands}}

## Checklist prima di consegnare

- [ ] Il codice è nel layer e nel componente giusto (tabella sopra).
- [ ] Nessun {{ImportKeyword}} del Core verso UserInterface/Infrastructure o verso un altro componente.
- [ ] Nessuna logica di business in controller, comandi CLI, adapter o handler.
- [ ] I tool esterni passano da una port; la port non ricalca l'API della libreria.
- [ ] Eventi tra componenti: nello Shared Kernel, al passato, senza entità complete dentro.
- [ ] I nomi usano il linguaggio ubiquo e dichiarano il ruolo.
- [ ] Test del dominio/caso d'uso aggiunti o aggiornati, con mock delle port (niente DB/HTTP).
- [ ] Build, test e controlli architetturali verdi.
- [ ] Codice in {{CodeLanguage}}, commenti in {{CommentsLanguage}}, documentazione in {{AiDocumentationLanguage}}: preferenze indipendenti, anche nei blocchi di codice dei documenti.
- [ ] Identificatori modificabili con parole intere, senza abbreviazioni; sole eccezioni per API/contratti tecnici invarianti.
- [ ] Messaggi di commit e branch in inglese; nessuna imposizione sulla lingua della conversazione.
- [ ] I documenti di `docs/` collegati alla modifica sono aggiornati (`/aggiorna-documentazione`).
- [ ] La verifica di formattazione del codice è verde.

## Cosa NON fare mai

- Modificare dati di un altro componente (si possono solo **leggere**, in sola lettura).
- Allargare lo Shared Kernel "per comodità": ogni aggiunta impatta tutti i componenti.
- Aggiungere metodi alle entità solo per comodità della UI.
- Usare tipi del framework/vendor (ORM, HTTP, SDK di terzi) dentro il Core.
- Creare proxy/servizi vuoti che passano la chiamata senza logica.
- Disattivare, saltare o "aggiustare" i test architetturali per farli passare.
- Aggiungere dipendenze/pacchetti senza chiedere conferma all'utente.
- Consegnare una modifica senza aver aggiornato la documentazione collegata in `docs/`.
- Confondere le tre preferenze linguistiche o imporle alla conversazione: applica separatamente `{{CodeLanguage}}`, `{{CommentsLanguage}}` e `{{AiDocumentationLanguage}}` come definito in `docs/standard/LINGUA_CODICE_E_DOCUMENTAZIONE.md`.
- Disattivare regole di formattazione o di lint per far passare un controllo.

{{StackNotes}}

## Per approfondire

- `docs/architettura/EXPLICIT_ARCHITECTURE.md` — la teoria completa (principi, CQRS, eventi, anti-pattern).
- `docs/architettura/CONVENZIONI_NAMING.md` — come chiamare file, classi, cartelle.
- `docs/adr/` — perché il progetto è fatto così.
