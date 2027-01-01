# ExplicitArchitectureStructureCreator 2.0

Console app .NET 8 che genera la struttura di base di un progetto **Explicit Architecture** (DDD + Ports & Adapters + Onion/Clean + CQRS)
pronta per essere sviluppata insieme a **Claude Code**: regole, policy, standard e comandi guidati sono scritti in file `.md`
(in italiano o inglese, a scelta) posizionati **nella cartella a cui si applicano**.

Il wizard chiede tre lingue indipendenti: **commenti**, **identificatori del codice** e **documentazione AI**.
I default sono rispettivamente inglese, inglese e italiano. Gli identificatori generati usano parole intere, senza abbreviazioni;
keyword, API esterne e contratti tecnici architetturali restano invariati, come i nomi di progetto/componenti forniti dall’utente.

## Requisiti

- .NET SDK 8 o superiore.
- Per compilare il progetto **generato** (profilo `dotnet`) serve accesso a nuget.org al primo build.

## Uso

```bash
# modalità guidata: risponde alle domande con default proposti
dotnet run --project src/src/ExplicitArchitectureStructureCreator

# modalità da riga di comando (le opzioni mancanti vengono chieste dal wizard)
dotnet run --project src/src/ExplicitArchitectureStructureCreator -- --name Shop --components Billing,Catalog --ui webapi,cli --output C:/progetti

# senza domande (valori di default per ciò che manca)
dotnet run --project src/src/ExplicitArchitectureStructureCreator -- -n Shop -y

# anteprima senza scrivere nulla
dotnet run --project src/src/ExplicitArchitectureStructureCreator -- -n Shop -y --dry-run
```

| Opzione | Significato |
|---------|-------------|
| `-n, --name` | Nome del progetto in PascalCase (`Shop`, `Acme.Shop`) |
| `-o, --output` | Cartella in cui creare la cartella del progetto (default: cartella corrente) |
| `-b, --backend` | `csharp` (default), `php`, `python`, `java` |
| `-f, --frontend` | `none` (default), `blazor`, `angular`, `react`, `vue` |
| `-p, --profile` | Alias deprecato: `dotnet` equivale a `--backend csharp` |
| `--comments-language` | `it` / `en` (default `en`), alias `italian` / `english` |
| `--code-language` | `it` / `en` (default `en`): identificatori e diagnostica |
| `--ai-docs-language` | `it` / `en` (default `it`): README, docs, CLAUDE.md e comandi AI |
| `-c, --components` | Componenti (bounded context) separati da virgola; il suffisso `Component` è facoltativo |
| `-u, --ui` | UI .NET da generare: `webapi`, `cli` o entrambe (default: `webapi`) |
| `--no-sample` | Non genera il componente di esempio `NoteComponent` |
| `--no-workflow` | Non genera il workflow degli agenti (subagent, `/avvia-lavoro`, `/chiudi-lavoro`, hook, template PR) |
| `--production-branch` | Ramo di produzione protetto del workflow (default `main`) |
| `--integration-branch` | Ramo di integrazione protetto, base delle PR (default `staging`) |
| `--model-<ruolo>` | Modello di un subagent: `planner`, `architect`, `reviewer` (default `sonnet`), `implementer`, `verifier`, `doc-writer`, `git-publisher` (default `haiku`) |
| `--dry-run` | Mostra cosa verrebbe creato senza scrivere |
| `-y, --yes` | Nessuna domanda |
| `-h, --help` | Aiuto |

Il tool **non sovrascrive mai** file esistenti. Le preferenze linguistiche sono registrate in `.scaffolding.json`:
un rilancio con le stesse preferenze aggiunge soltanto i file mancanti; con preferenze diverse viene bloccato.
Una cartella non vuota senza metadati viene rifiutata: i progetti preesistenti non vengono convertiti automaticamente.
`--dry-run` controlla anche questi vincoli ma non scrive alcun file.

Esempio dalla root del repository: codice inglese, commenti italiani, documentazione AI inglese:

```bash
dotnet run --project src/src/ExplicitArchitectureStructureCreator -- -n Shop -y --comments-language it --code-language en --ai-docs-language en
```

In italiano il sample diventa `NotaComponent`, con operazioni come `CreaNotaCommand`; i suffissi tecnici
`Component`, `Command`, `Query`, `DomainEvent` restano invariati. I percorsi documentali e i nomi dei comandi AI
(es. `/nuovo-componente`) rimangono stabili in entrambe le lingue.

## Workflow degli agenti

Oltre ai comandi di scaffolding, il progetto generato contiene il workflow di lavoro con i subagent di Claude Code
(disattivabile con `--no-workflow` o rispondendo `n` alla domanda del wizard). Il wizard chiede i due rami protetti
e **il modello di ciascuno dei sette subagent**; il valore va nel campo `model:` di `.claude/agents/<progetto>-<ruolo>.md`
e può essere un alias (`sonnet`, `haiku`, `opus`, `inherit`) o un ID modello completo, anche di un gateway aziendale.
I valori non sono verificati dal tool: devono essere accettati dal proprio ambiente Claude Code.

```
.claude/agents/            <progetto>-{planner,architect,reviewer,implementer,verifier,doc-writer,git-publisher}.md
.claude/commands/          /avvia-lavoro (ramo da integrazione) e /chiudi-lavoro (verifica, doc, review, commit, push, PR)
.claude/hooks/             guard-protected-branches.js e guard-protected-files.js (richiedono Node.js)
.claude/settings.json      permessi ask/deny e registrazione degli hook (nessun segreto)
.claude/rules/             sintesi operativa del workflow
docs/standard/WORKFLOW_AGENTI.md   fonte unica: ruoli, modelli, rami, fasi, enforcement
.github/pull_request_template.md   template PR con i comandi di verifica dello stack scelto
```

I rami di produzione e integrazione sono intoccabili per gli hook; ogni lavoro nasce in `feature/*`, `fix/*` o `chore/*`
e arriva all'integrazione solo con una PR. Gli hook non sostituiscono la branch protection di GitHub, da impostare a mano.
Il valore predefinito dei modelli segue il principio decisione, analisi, pianificazione e review sul modello più capace,
esecuzione su quello più leggero. I modelli non sono scritti nei metadati: si cambiano modificando il campo `model:`.

## Profili

### `dotnet`

Una solution .NET 8 che **compila e passa i test appena generata**:

```
<Nome>/
├── CLAUDE.md, README.md, .editorconfig, .gitignore, Directory.Build.props
├── .claude/commands/          /nuovo-componente /nuovo-caso-uso /nuova-porta /nuovo-evento /verifica-architettura
├── .claude/{agents,hooks,rules}, settings.json   workflow degli agenti (vedi sotto)
├── docs/                      teoria, convenzioni di naming, ADR 0001 con le scelte architetturali, glossario
├── lib/DotNetExtensions/      mattoni DDD/CQRS: aggregate root, ID tipizzati, eventi, bus CQRS in-process
├── src/<Nome>.sln
├── src/<Nome>.Core/           Component/<X>Component/{Application,Domain}, Port/, SharedKernel/
├── src/<Nome>.Infrastructure/ adapter (InMemory, System clock, Log notifier)
├── src/user-interface/        <Nome>.Web.Api e/o <Nome>.Cli (composition root)
└── tests/                     <Nome>.Core.Tests e <Nome>.Architecture.Tests (NetArchTest)
```

I **test architetturali** fanno rispettare automaticamente le regole: Core che non dipende da Infrastructure/UI/framework,
componenti che non si conoscono tra loro, Domain che non dipende da Application/Port, Shared Kernel indipendente,
eventi nello Shared Kernel, naming dei ruoli, niente `Utils`/`Helpers`. I nuovi componenti vengono controllati senza toccare i test.

Il componente di esempio `NoteComponent` mostra un caso completo: command, query, aggregate con invarianti, evento di dominio
nello Shared Kernel, listener, port (`IClock`, `INotifier`), adapter in-memory, controller, verbo CLI e test con fake.

Il bus CQRS usa **MediatR 12.x** dietro le interfacce di `lib/DotNetExtensions`; gli handler vengono registrati
per convenzione con Scrutor. La versione 13 e successive hanno licenza commerciale.

### `agnostic`

Solo cartelle e istruzioni per Claude Code, per qualunque linguaggio (PHP, TypeScript, Python, frontend).
Include `docs/architettura/ENFORCEMENT.md` con le configurazioni pronte di Deptrac, dependency-cruiser, import-linter e ArchUnit.

## Struttura del tool

```
src/ExplicitArchitectureStructureCreator/
├── Program.cs                   flusso: argomenti → wizard → piano → scrittura → riepilogo
├── Cli/                         parser degli argomenti, wizard interattivo, report su console
├── Model/                       opzioni di generazione e validazione dei nomi
├── Generation/                  profili (IStructureProfile), PlanBuilder, writer idempotente, .sln builder, versioni NuGet
└── Templates/
    ├── TemplateRepository.cs    legge i template incorporati nell'assembly
    ├── TemplateRenderer.cs      sostituisce i segnaposto {{Nome}} (un segnaposto sconosciuto è un errore)
    └── Resources/
        ├── Common/              .md comuni ai profili (CLAUDE.md di ogni livello, docs, ADR, comandi Claude Code)
        ├── DotNet/              codice, progetti e note .NET (Notes/*.md vengono iniettate nei CLAUDE.md comuni)
        └── Agnostic/            README, ENFORCEMENT e note indipendenti dal linguaggio
tests/ExplicitArchitectureStructureCreator.Tests/   test di parser, wizard, validazione, template, profili e writer
```

### Modificare o aggiungere contenuti

- **Cambiare una regola**: modifica il `.tpl` corrispondente in `Templates/Resources`. I file sono `.md`/`.cs` normali con estensione `.tpl`.
- **Note specifiche di uno stack**: `Templates/Resources/<Profilo>/Notes/<Sezione>.md.tpl` viene inserito al posto di `{{StackNotes}}`.
- **Nuovo profilo** (es. `php`): implementa `IStructureProfile`, aggiungi il valore a `ProfileKind` e registralo in `StructureProfileFactory`.
- **Workflow degli agenti**: template in `Templates/Resources/Common/Workflow` (mirror inglese in `English/`, solo per i `.md`), pianificati da `Generation/WorkflowPlan.cs`. Nuovo ruolo: aggiungilo a `WorkflowAgentRole`, a `WorkflowPlan` e crea il template dell'agente.
- **Aggiornare le versioni NuGet** del progetto generato: `Generation/CommonPlan.cs` (`PackageVersions`).

```bash
dotnet build src/ExplicitArchitectureStructureCreator.sln
dotnet test src/ExplicitArchitectureStructureCreator.sln
```
