# Explicit Architecture — Istruzioni per Claude Code

> **Riferimento teorico completo.** Per {{ProjectName}} le scelte aperte di questo documento sono già state decise in
> [`docs/adr/0001-scelte-architetturali.md`](../adr/0001-scelte-architetturali.md) e la struttura concreta delle cartelle è in
> [`/CLAUDE.md`](../../CLAUDE.md). In caso di differenza (es. `Components/` qui vs `Component/` nel progetto) **vale l'ADR**.

> Questo documento istruisce un agente (Claude Code) su cosa sia l'**Explicit Architecture** di Herberto Graça e su come rispettarla quando progetta, scrive o modifica software.
> Sintesi di: DDD, Ports & Adapters (Hexagonal), Onion, Clean Architecture, CQRS, Event-Driven e SOA.
> Leggilo per intero prima di creare o modificare codice. Le regole sono **linee guida**: "l'applicazione è il territorio", il caso d'uso reale decide il livello di rigore. Dove il documento indica una scelta aperta, decidila nel contesto e rendila esplicita.

---

## 1. Principi guida

- **Low coupling, high cohesion**: ogni scelta serve a rendere il cambiamento facile, rapido e sicuro.
- **Il business logic è il centro**: va isolato da delivery mechanism (web, CLI, API) e da tool (DB, search engine, API di terzi, framework).
- **Le dipendenze puntano sempre verso il centro.** Nulla di interno conosce qualcosa di esterno.
- **L'architettura deve essere esplicita nel codice**: struttura di cartelle, namespace e nomi devono mostrare dominio e ruolo architetturale. L'architettura esiste comunque; la scelta è se averne il controllo.
- **Granularità del disaccoppiamento**: scegli in base a requisiti funzionali, orizzonte temporale, vita attesa dell'applicazione ed esperienza del team. Non introdurre pattern complessi (bus, event sourcing, microservizi) senza un bisogno reale.

---

## 2. I tre blocchi fondamentali

| Blocco | Contenuto |
|---|---|
| **User Interface** | Qualsiasi delivery mechanism: web, API REST/GraphQL, CLI, mobile, webhook. Anche chiamanti non umani. |
| **Application Core** | La logica di business. È "l'applicazione". Non deve dipendere da quale UI la attiva né da quali tool usa. |
| **Infrastructure** | Codice che collega il core ai tool: DB, search engine, queue, client SMS, API di terzi. |

Flusso tipico: `UI → Application Core → Infrastructure → Application Core → UI (risposta)`.

### Tool: driving vs driven

- **Driving (primary)**: tool che dicono all'app cosa fare (web server, console CLI).
- **Driven (secondary)**: tool a cui l'app dice cosa fare (database engine, search engine, servizio email).

La distinzione determina come si costruisce il codice di collegamento.

---

## 3. Ports & Adapters

### Port
- Punto di ingresso/uscita del core, **agnostico rispetto al consumatore**. Di solito un'interfaccia (o più interfacce + DTO).
- **Le port vivono DENTRO il core.**
- **La port si modella sui bisogni del core, mai sull'API del tool.** Se la port ricalca la libreria esterna, hai fallito: sarà impossibile sostituirla.

### Adapter
Classe che trasforma un'interfaccia in un'altra: implementa una interfaccia e riceve l'altra via costruttore, traducendo e inoltrando le chiamate.

| | **Driving (primary) adapter** | **Driven (secondary) adapter** |
|---|---|---|
| Lato | UI | Backend / tool |
| Ruolo | Avvia azioni sul core | Reagisce alle azioni del core |
| Esempi | Controller, comando CLI, view | Repository, wrapper del search engine, ORM, client SMS |
| Port | Il core espone la port (use case). L'adapter la **usa**, ricevendola via constructor injection. | La port è nel core. L'adapter la **implementa** ed è iniettato dove la port è tipizzata. |
| Dove vive | Fuori dal core (`UserInterface`) | Fuori dal core (`Infrastructure`) |

Con un Command/Query Bus, l'adapter driving costruisce un Command o una Query e la passa al bus.

### Inversion of control
Gli adapter dipendono dal tool **e** dalla port; il core dipende solo dalla port. Il tool può cambiare senza toccare il core.

### Esempi
- **Search engine**: port `UserSearchInterface` nel core; adapter `UserSearchSolrAdapter` e `UserSearchElasticsearchAdapter` in Infrastructure. Passare da SOLR a Elasticsearch = nuovo adapter + cambio di configurazione DI. Un factory può scegliere l'adapter a runtime.
- **Più delivery mechanism**: lo use case `UserProfileUpdate` (Application Service) è invocato da un controller web, da un comando CLI e da un controller API: ognuno è un driving adapter distinto sullo stesso use case.
- **SMS**: port in `Core/Port/SmsClient/`; adapter in `Infrastructure/SmsClient/MessageBird/` e `.../Twilio/`; la configurazione per paese sceglie quale iniettare.

### Benefici
Isolamento da tecnologia e vendor, isolamento dal delivery mechanism, testabilità (stub/mock della port; use case testabili senza UI né DB), prototipazione rapida.

---

## 4. Application Core

Organizzato in layer concentrici (Onion / Clean / DDD). Dal bordo al centro: **Application Layer → Domain Layer (Domain Services → Domain Model)**.

### Regola di dipendenza
1. I layer esterni dipendono da quelli interni; **gli interni non sanno nulla degli esterni**.
2. Gli interni definiscono le interfacce; gli esterni le implementano (Dependency Inversion a livello architetturale).
3. I layer esterni possono chiamare **direttamente qualunque layer interno**: niente metodi/classi proxy privi di logica solo per "passare" da un layer.
4. Il core deve poter compilare ed essere eseguito senza infrastruttura né delivery mechanism; gli adapter si sostituiscono con mock nei test.
5. Il dato che attraversa un confine ha la forma più comoda per il cerchio interno.
6. Le entità non dipendono da nulla fuori dal dominio (a differenza dell'architettura a layer classica, dove l'entità può usare repository).

### 4.1 Application Layer
Contiene gli **use case** (attivabili da una o più UI) e **orchestra** il dominio. **Non contiene business logic.**

Contenuto:
- **Application Service** e relative interfacce.
- **Port** verso i tool (ORM/persistence, search, messaging, ecc.).
- **Command / Query e relativi Handler** (se si usa un bus).
- **Application Event**: effetti collaterali dello use case (email, notifiche push, notifiche a terzi, avvio di uno use case in un altro componente).

**Passi tipici di un Application Service:**
1. Usa un repository per trovare una o più entità.
2. Dice alle entità di eseguire la logica di dominio.
3. Usa il repository per persistere le modifiche.

**Command Handler** — scelta aperta: (a) contiene l'intera logica dello use case, oppure (b) è solo wiring che delega a un Application Service. Usa (b) solo se la logica va riusata tra più handler o se esistono già servizi; altrimenti (a).

**Interfaccia dell'Application Service**: opzionale. Spesso si omette perché i servizi sono interni e raramente sostituiti; si aggiunge quando serve per test double o per più implementazioni.

### 4.2 Domain Layer
Dati e logica specifici del dominio, **indipendenti dai processi che li attivano**. Non conosce l'Application Layer.

- **Domain Service**: logica che coinvolge più entità e non appartiene a nessuna. Sta qui (non nell'Application Layer) perché sia riusabile. Può usare altri Domain Service e il Domain Model; **non conosce Application Service né Repository**.
- **Domain Model** (il centro, non dipende da nulla di esterno): Entity, Value Object, Enum e altri oggetti di dominio.
- **Domain Event**: emessi al cambiare dei dati, portano i nuovi valori (utili per Event Sourcing).

### 4.3 Repository e persistence — scelta aperta
Due astrazioni possibili:
- **Persistence interface**: astrae l'ORM (cambi ORM senza toccare il core).
- **Repository interface**: astrae motore di persistenza e linguaggio di query (cambi MySQL → MongoDB: stessa persistence interface, nuovi repository).

Le repository interface come port sono l'opzione più semplice; una port ORM è più "corretta". Decidi in team e documenta la scelta.

---

## 5. DDD essenziale

- **Ubiquitous Language**: vocabolario condiviso tra business, tecnologia e codice, senza ambiguità. Classi, metodi, proprietà e moduli devono usare i termini del dominio; se il linguaggio cambia, **rifattorizza il codice**.
- **Layer DDD**: User Interface, Application, Domain, Infrastructure (mappati ai blocchi di questo documento).
- **Bounded Context**: modello diviso in parti isolate, ciascuna con il proprio contesto. Isolamento via logica tecnica disaccoppiata, codebase separate, schemi DB separati o organizzazione dei team. Criteri (Jacobson): forte coesione funzionale interna, accoppiamento debole tra sottosistemi, raggruppare ciò che cambia insieme, minimizzare la comunicazione tra sottosistemi.
- **Anti-Corruption Layer (ACL)**: middleware tra due sottosistemi in modo che ciascuno dipenda dall'ACL e non dall'altro. Adatta l'API, traduce dati/comandi, stabilisce la comunicazione. Indispensabile con sistemi legacy o non controllati: impedisce al modello altrui di "contaminare" il tuo.
- **Shared Kernel**: codice di dominio/applicazione condiviso tra componenti perché restino disaccoppiati tra loro (vedi §7). **Piccolo; non modificarlo senza consultare chi lo usa.**
- **Generic Subdomain**: sottodominio non specifico dell'app (es. finanza, autenticazione). Usa una libreria esistente; se lo costruisci, tienilo fuori dal codice principale (pacchetto via dependency manager).

---

## 6. Componenti — "package by component"

Oltre ai layer, il codice si segrega per **sottodominio / bounded context** ("screaming architecture": la struttura dichiara cosa fa l'app). Esempi: Authentication, Authorization, Billing, User, Review, Account.

- **Non** "package by layer" e non solo "package by feature": package by **component**.
- Un componente è un **modulo di dominio**. Adapter e librerie generiche non sono componenti.
- Bounded context come Authentication/Authorization possono essere trattati come tool esterni: wrappali in un adapter dietro una port.
- **Regola ferrea: un componente non ha alcun riferimento a unità di codice di un altro componente, nemmeno interfacce.** DI e Dependency Inversion da sole non bastano: servono costrutti architetturali (eventi, shared kernel, discovery service).

---

## 7. Comunicazione tra componenti

### 7.1 Attivare logica in un altro componente
- A emette un **application/domain event** tramite un **event dispatcher**; B è in ascolto e agisce. A dipende dal dispatcher, non da B.
- Se la classe evento sta in A, B diventa accoppiato ad A → metti l'evento nello **Shared Kernel**.
- Per esigenze sincrone/immediate: **discovery service** che A interroga (o che inoltra la richiesta a B).
- Funziona in monoliti e in sistemi distribuiti.

### 7.2 Ottenere dati da un altro componente
- Un componente **può leggere** qualsiasi dato, **non può modificare** dati che non possiede.
- **Storage condiviso**: una query object legge i dati dell'altro componente in sola lettura.
- **Storage segregato**: ogni componente possiede i propri dati (single source of truth) e tiene **copie locali read-only** dei dati altrui. Il proprietario emette domain event con le modifiche; chi ha le copie li ascolta e si aggiorna (eventual consistency).

### 7.3 Shared Kernel
- Contenuto: eventi (dominio e applicazione) e i tipi di dato che usano (entity ID, value object, enum), specification object. **Mai entità complete negli eventi** (difficili da serializzare).
- Deve essere **minimo** e **disaccoppiato** dal resto: i componenti dipendono dal kernel, non tra loro. Il core dipende dallo Shared Kernel, che sta *sotto* i layer concentrici e non dipende dal resto del codice. Facile da estrarre in libreria (utile se un bounded context diventa microservizio).
- In sistemi poliglotti: definizioni in formato neutro (JSON/XML/YAML) da cui ogni componente genera la propria implementazione.
- In un monolite l'evento può stare nel componente che lo emette per comodità.

---

## 8. Flusso di controllo

I controller (driving adapter) sono fuori dal core e lo attraversano in ingresso.

### Senza Command/Query Bus
- Il controller dipende da un **Application Service** (command) o da una **Query** (lettura).
- **Query path**: la Query restituisce un **DTO** → ViewModel (può contenere logica di view) → View.
- **Command path**: l'Application Service dipende da Repository (che restituiscono Entity), opzionalmente da Domain Service e da un event dispatcher.

### Con Command/Query Bus
- Il controller dipende dal **Bus** e da un Command o Query: istanzia il messaggio e lo passa al bus.
- Bus, messaggio e Handler **non si referenziano a vicenda**: la mappa messaggio→handler è in configurazione.
- L'Handler può contenere tutta la logica; estrai un Application Service solo se serve riuso tra handler.

### Clean Architecture (EBI) — variante equivalente
Controller costruisce Request Model → chiama l'Interactor (use case) via boundary → l'Interactor recupera Entity via gateway interface, orchestra, costruisce il Response Model → Presenter/ViewModel → View. Variante preferita dall'autore: l'Interactor restituisce un DTO e il controller risponde al client (MVP).

---

## 9. CQS / CQRS

- **CQS** (Meyer): un metodo o è una *query* (restituisce dati, nessun effetto collaterale) o è un *command* (cambia stato, non restituisce dati). "Fare una domanda non deve cambiare la risposta."
- **Command**: incapsula un processo di business e l'**intento** dell'utente (es. `RegisterUser`, non un generico "update"). Comandi di intento e CRUD semplici possono coesistere, senza confonderli.
- **Command ≠ Handler**: il Command è un **DTO** (dati); l'**Handler** contiene la logica (`execute(Command): void`).
- **Command Bus**: dispatcher centrale. Punto naturale per cross-cutting concern, aggiunti con **decorator** a matrioska: validazione prima dell'handler, transazione DB, accodamento sync/async. L'async migliora le risposte e permette il replay di comandi falliti.
- **Query side**: restituisce solo dati, **non serve** entità di dominio, hydration ORM né aggregati: prende i dati grezzi che il template richiede. Ottimizzazioni possibili: read store separato, view DB, document/key-value store. Query object o query bus restituiscono dati o ViewModel.
- **Command side**: orientato al comportamento (DDD). Senza letture: le entità non espongono stato interno, i repository hanno pochi metodi oltre a `GetById`, gli aggregati si disegnano sul comportamento, spesso si possono eliminare le relazioni ORM (mantenendo le foreign key).
- **Eventi**: dopo un comando riuscito, l'handler pubblica un evento, nominato come il comando **al passato**.
- CQRS è **opzionale e applicabile in parte** (solo command side, o senza bus). Usalo solo se serve.

---

## 10. Event-Driven Architecture

**Quando usare eventi:** (1) disaccoppiare componenti; (2) task asincroni lenti e non urgenti (es. email dopo un ordine); (3) audit log delle modifiche di stato. Altrimenti evita: l'abuso produce flussi "spaghetti" impossibili da seguire.

- **Dispatcher**: libreria generica e indipendente.
- **Event**: descrive qualcosa **già accaduto**; vive nello Shared Kernel (in monolite può stare nel componente emittente).
- **Event Listener**: reagisce a un evento (nome: `UserRegisteredEventListener`); è il default.
- **Event Subscriber**: reagisce a più eventi; rischia di violare SRP, usalo con intento singolo e chiaro.

**Pattern (Fowler):**
- **Event Notification**: eventi minimi (ID, timestamp). Resiliente, bassa latenza; rischio spaghetti.
- **Event-Carried State Transfer**: il proprietario pubblica la nuova versione completa; i consumer tengono copia read-only. Niente chiamate remote, più resilienza; costo: dati duplicati e complessità nei consumer.
- **Event Sourcing**: si memorizzano tutti i cambi di stato come eventi append-only; lo stato si ricava rigiocandoli. Correzioni via *reversal transaction*, non cancellazione. Snapshot per evitare replay completo; projection per analisi.
  - Rischi: side effect esterni durante il replay (disattivali in "replay mode"), query esterne (salva i valori originali), regole di business che cambiano (usa strategy per periodo).
  - Regole: eventi "stupidi" (registrano *cosa* è cambiato, non il perché); le interazioni esterne non devono dipendere dagli eventi.

Costi: complessità concettuale e tecnica, debug e test più difficili. Applica ogni pattern solo dove i benefici superano la complessità.

---

## 11. SOA e Microservizi (quando serve andare oltre)

Il primo passo è **un monolite con componenti/bounded context disaccoppiati**. SOA/microservizi aggiungono confini più rigidi quando team e codebase crescono, e vanno adottati **solo con un bisogno reale** di evoluzione, scalabilità o deploy indipendenti.

- Principi SOA: composabilità, servizi di business riusabili, indipendenza dalla tecnologia, autonomia.
- Modella i servizi sui **sottodomini di business**; ogni servizio è un bounded context che nasconde l'implementazione.
- **Non esporre CRUD grezzo** come servizio (sposta le regole sui chiamanti e rischia l'integrità dei dati).
- Preferisci chiamate remote **esplicite e coarse-grained**; formato messaggi neutro (JSON/XML) su canale affidabile.
- Microservizi: servizi piccoli, autonomi, ciascuno proprietario del proprio stato; "smart endpoints, dumb pipes"; logica di business solo nei servizi (mai nel bus).
- Costi: complessità operativa (DevOps), eventual consistency ovunque, test più difficili, gestione dei cambi di API.
- **Anti-pattern Ravioli**: troppi servizi troppo piccoli, senza significato di dominio autonomo.
- ESB: adatto solo a integrare applicazioni non possedute; rischio di logica centralizzata e single point of failure.

---

## 12. Struttura di cartelle / namespace

```
src/
├── UserInterface/                 # driving adapters
│   ├── Api/                       # REST, webhook, SOAP legacy, GraphQL
│   │   └── <UiName>/              # un namespace per API, se serve
│   ├── Cli/
│   └── Website/                   # es. sito utenti, sito admin
│       └── <UiName>/
├── Infrastructure/                # driven adapters
│   └── <ToolType>/                # Orm, MessageQueue, SmsClient, ...
│       └── <Vendor>/              # Doctrine, Propel, MessageBird, Twilio, ...
└── Core/
    ├── Components/
    │   └── <Component>/
    │       ├── Application/       # use case, application service, handler, application event
    │       └── Domain/            # entity, value object, domain service, domain event
    ├── Port/
    │   └── <ToolType>/            # interfacce (e DTO, value object, query object, builder...) per ogni tool
    └── SharedKernel/              # codice condiviso tra componenti (minimo)
```

Le *language extension* (es. un `DateTime` esteso, una classe `Uuid`) stanno accanto a questi come layer a sé.

### Dove va cosa

| Elemento | Posizione |
|---|---|
| Driving adapter (controller, comando CLI) | `UserInterface/...` |
| Driving port (use case) | `Core/Components/<Component>/Application/...` |
| Driven port | `Core/Port/<ToolType>/...` |
| Driven adapter | `Infrastructure/<ToolType>/<Vendor>/...` |
| Domain Model / Domain Service | `Core/Components/<Component>/Domain/...` |
| Eventi condivisi, ID, enum condivisi | `Core/SharedKernel/...` |

### Regole
- **UI**: separa prima per delivery mechanism, poi per singola UI se serve. **Infrastructure**: prima per tipo di tool, poi per vendor (permette più adapter per la stessa port, es. due provider SMS o due ORM in migrazione).
- **Componenti**: parti con le classi direttamente in `Application/` e `Domain/`; crea sottocartelle solo quando le classi crescono; **niente cartelle con una sola classe**. Raggruppare per soggetto (invoice) o per ruolo tecnico (repository, service) è una scelta di foglia a basso impatto, modificabile.
- **Port**: un namespace per tool; possono contenere più delle sole interfacce (value object, DTO, builder, query object, ecc.).
- **Niente `Utils` / `Commons`**: diventano un secchio senza coesione concettuale. I pacchetti devono avere **coesione concettuale e regole d'uso esplicite** (es. un client CLI va sotto `Infrastructure/Cli` e implica una port nel core).
- **Language extension**: codice che "dovrebbe essere del linguaggio" ma non lo è; resta sotto il tuo controllo; se usa librerie di terzi, wrappale. Decidi se trattare un pacchetto come "linguaggio" in base a quanto è probabile sostituirlo (se dubiti, port + adapter).
- Il Core non deve mai importare da `UserInterface` né da `Infrastructure`.

---

## 13. Naming

- Il nome deve comunicare **dominio + ruolo architetturale**: `InvoiceRepository` dice che concetto (Invoice) e che ruolo (repository), quindi dove sta e come si usa.
- **Non suffissare tutto**: niente `...Entity` sulle entity (rumore ridondante).
- Event: `UserRegistered` (passato). Command: intento imperativo (`RegisterUser`). Listener: nome dell'evento + `Listener` (`UserRegisteredEventListener`). Adapter: ruolo + tool (`UserSearchSolrAdapter`).
- Termini del codice = termini della Ubiquitous Language.
- Gli identificatori modificabili definiti dal progetto usano **parole intere, niente abbreviazioni**, anche per indici, variabili temporanee, file e segmenti di namespace/cartella. Sole eccezioni per compatibilità con keyword, API/framework e contratti tecnici esplicitamente invarianti; nessuna esenzione generica per acronimi. Conserva suffissi come `Component`, `Command`, `DomainEvent` e i nomi realmente generati. Vedi `CONVENZIONI_NAMING.md` e `../standard/LINGUA_CODICE_E_DOCUMENTAZIONE.md`.

---

## 14. Enforcement automatico

Le regole architetturali vanno **verificate automaticamente in CI**, come i test.
- PHP: **Deptrac** (YAML con layer e dipendenze consentite; può generare un diagramma con le violazioni).
- .NET: **NetArchTest**.
- Altri stack: usa un equivalente (ArchUnit per Java, dependency-cruiser per JS/TS, import-linter per Python, ecc.) con le stesse regole: `Core` non dipende da `UserInterface`/`Infrastructure`; `Domain` non dipende da `Application`; componenti non dipendono tra loro (solo da `SharedKernel`).

---

## 15. Checklist operativa per l'agente

Prima di scrivere o modificare codice:

1. **Dove sta questo codice?** UI, Core (Application o Domain, di quale componente) o Infrastructure?
2. **È logica di business?** Se sì → Domain (entity/value object/domain service). Se è orchestrazione → Application Service/Handler. Mai nel controller.
3. **Il core ha bisogno di un tool esterno?** Definisci prima la **port** in `Core/Port/<ToolType>/` sui bisogni del core, poi l'**adapter** in `Infrastructure/<ToolType>/<Vendor>/`.
4. **Nuova UI o nuovo canale?** Crea un driving adapter che invoca lo use case esistente; non duplicare logica.
5. **Tocca un altro componente?** Niente import diretti: usa evento (+ Shared Kernel), query in sola lettura o discovery service. Mai scrivere dati altrui.
6. **Lettura o scrittura?** Se usi CQRS: le query non usano entity, i command non restituiscono dati.
7. **Le dipendenze puntano verso il centro?** Controlla ogni `import`/`use`.
8. **Il nome usa la Ubiquitous Language** e indica il ruolo?
9. **Serve davvero un pattern avanzato** (bus, eventi, event sourcing, microservizi)? Se non c'è un bisogno concreto, non introdurlo.
10. **Aggiungi/aggiorna test** del core con mock delle port (nessun DB/HTTP necessario) e rilancia i controlli architetturali.

### Anti-pattern / divieti

- Business logic nei controller o nelle view.
- Metodi aggiunti alle entity per soddisfare un template/UI.
- Librerie esterne nel core (type hint, sottoclassi, istanziazioni dirette del vendor).
- Port che ricalcano l'API del tool.
- Logica riusabile di dominio nell'Application Layer.
- Entity che usano repository; Domain Service che conoscono Application Service o Repository.
- Un componente che importa classi (anche interfacce) di un altro.
- Shared Kernel grande, o con entità complete negli eventi.
- Pacchetti `Utils`/`Commons`.
- Layer "proxy" senza logica solo per rispettare una gerarchia.
- Esporre CRUD grezzo come servizio; microservizi troppo piccoli (Ravioli).
- Eventi usati ovunque (flussi spaghetti) o eventi che contengono il "perché" invece del "cosa".
- Cambiare il Shared Kernel senza valutare l'impatto su tutti i componenti.

---

## 16. Glossario

| Termine | Significato |
|---|---|
| **Port** | Interfaccia nel core che specifica come un tool usa il core o come il core usa un tool. |
| **Driving / Primary Adapter** | Adapter che avvia azioni sul core (controller, CLI). |
| **Driven / Secondary Adapter** | Adapter che implementa una port del core verso un tool (repository, client). |
| **Application Service / Use Case** | Orchestra il dominio per realizzare un caso d'uso; nessuna business logic. |
| **Domain Service** | Logica di dominio multi-entità non appartenente a una singola entità. |
| **Entity / Value Object** | Oggetti del Domain Model; le entity hanno identità, i value object no. |
| **Domain Event** | Evento di dominio emesso al cambio di dati. |
| **Application Event** | Evento di effetto collaterale di un use case (email, notifiche, ecc.). |
| **Command / Query** | Messaggi (DTO) di scrittura / lettura. |
| **Command Handler** | Esegue la logica di un Command. |
| **Command/Query Bus** | Dispatcher che instrada messaggi verso gli handler e ospita i decorator. |
| **DTO** | Data Transfer Object: dati che attraversano un confine. |
| **ViewModel** | Dati preparati per la view; può contenere logica di presentazione. |
| **Repository** | Astrazione di accesso alle entity (persistenza e query). |
| **Component** | Modulo di dominio (sottodominio / bounded context). |
| **Shared Kernel** | Piccolo codice condiviso tra componenti (eventi, ID). |
| **Bounded Context** | Parte isolata del modello con il proprio contesto. |
| **ACL** | Anti-Corruption Layer: traduce e isola tra due sottosistemi. |
| **Discovery Service** | Servizio che permette di raggiungere un altro componente senza accoppiamento diretto. |
| **Ubiquitous Language** | Vocabolario condiviso business–tecnologia–codice. |

---

## 17. Fonti

Herberto Graça — https://herbertograca.com :
1. Domain-Driven Design — `/2017/09/07/domain-driven-design/`
2. Ports & Adapters Architecture — `/2017/09/14/ports-adapters-architecture/`
3. Onion Architecture — `/2017/09/21/onion-architecture/`
4. Clean Architecture: standing on the shoulders of giants — `/2017/09/28/clean-architecture-standing-on-the-shoulders-of-giants/`
5. Event-Driven Architecture — `/2017/10/05/event-driven-architecture/`
6. From CQS to CQRS — `/2017/10/19/from-cqs-to-cqrs/`
7. Service Oriented Architecture (SOA) — `/2017/11/09/service-oriented-architecture-soa/`
8. **Explicit Architecture #01 — DDD, Hexagonal, Onion, Clean, CQRS… how I put it all together** — `/2017/11/16/explicit-architecture-01-ddd-hexagonal-onion-clean-cqrs-how-i-put-it-all-together/`
9. More than concentric layers — `/2018/07/07/more-than-concentric-layers/`
10. Reflecting architecture and domain in code — `/2019/06/05/reflecting-architecture-and-domain-in-code/`

Implementazioni di riferimento: `hgraca/explicit-architecture-php` (fork di Symfony Demo), `hgraca/explicit-architecture-reactjs`.
