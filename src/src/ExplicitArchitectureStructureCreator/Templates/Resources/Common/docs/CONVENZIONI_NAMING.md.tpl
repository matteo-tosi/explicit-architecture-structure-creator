# Convenzioni di naming — {{ProjectName}}

Il nome di ogni elemento deve dire **cosa** rappresenta nel dominio e **che ruolo** ha nell'architettura.
I termini di dominio vengono da [`docs/LINGUAGGIO_UBIQUO.md`](../LINGUAGGIO_UBIQUO.md).
Gli identificatori modificabili seguono **{{CodeLanguage}}**, i commenti **{{CommentsLanguage}}** e la prosa documentale **{{AiDocumentationLanguage}}**: sono preferenze indipendenti (vedi `../standard/LINGUA_CODICE_E_DOCUMENTAZIONE.md`).
Gli esempi non autorizzano a tradurre keyword, API esterne o suffissi tecnici invarianti: conserva `Component`, `Command`, `DomainEvent` e i contratti architetturali.

## Parole intere, niente abbreviazioni

- Classi, metodi, proprietà, parametri, variabili, costanti, test, file e segmenti modificabili di namespace/cartella usano **parole intere e significative** nella lingua scelta.
- Usa `repository`, non `repo`; `configuration`/`configurazione`, non `config`; `message`/`messaggio`, non `msg`. Anche indici e variabili temporanee devono essere descrittivi: niente nomi di una lettera.
- Non introdurre abbreviazioni come `id`, `Utc` o `DI` nei nomi modificabili: espandi il significato. Non esiste un'esenzione generale per acronimi comuni.
- Sole eccezioni: keyword, nomi imposti da API/framework, interfacce/override e contratti tecnici esplicitamente invarianti (per esempio `Guid`, `DateTime.UtcNow`, `AbstractGuid.Id`, `CancellationToken`, prefisso tecnico `I` delle interfacce; un nome abbreviato di metodo solo se imposto da un'interfaccia/override esterno). Documenta il vincolo di compatibilità e non copiarlo in nuovi nomi quando puoi usare parole intere.
- Le convenzioni della tabella si applicano al ruolo tecnico; il termine di dominio usa il nome reale del glossario. Esempi generati: `{{SampleName}}Component`, `{{CreateSampleName}}Command`, `{{GetSampleName}}Query`, `{{SampleCreatedName}}DomainEvent`.
- Messaggi di commit e nomi dei branch restano in inglese; queste regole non impongono la lingua della conversazione.

## Cartelle

| Elemento              | Convenzione                         | Esempio                                   |
|-----------------------|-------------------------------------|-------------------------------------------|
| Componente            | `<Nome>Component`                   | `BillingComponent`                        |
| Aggregato             | `<Aggregato>Aggregate`              | `InvoiceAggregate`                        |
| Caso d'uso            | una cartella per caso d'uso         | `Command/IssueInvoice/`, `Query/GetInvoice/` |
| Tool / vendor         | `<Tool>/<Vendor>`                   | `EmailSender/Smtp/`, `Persistence/EfCore/` |

## Tipi

| Ruolo                      | Convenzione                                   | Esempio                                  |
|----------------------------|-----------------------------------------------|------------------------------------------|
| Entità / aggregate root    | sostantivo del dominio, **senza** suffisso    | `Invoice`                                |
| Value object               | sostantivo del dominio                        | `Money`, `Email`                         |
| Identificatore tipizzato | `<Entità><IdentificatorePerIntero>` (i contratti invarianti preesistenti conservano i nomi richiesti) | `{{SampleIdentifierName}}` |
| Command                    | `<Verbo><Oggetto>Command` (intento, imperativo) | `IssueInvoiceCommand`                  |
| Command handler            | `<Command>Handler`                            | `IssueInvoiceCommandHandler`             |
| Command result             | `<Verbo><Oggetto>CommandResult`               | `IssueInvoiceCommandResult`              |
| Query | `<Lettura><Oggetto>Query` | `{{GetSampleName}}Query` |
| Query handler / result     | `<Query>Handler` / `<Query>Result`            | `GetInvoiceQueryHandler`                 |
| Evento di dominio          | `<Oggetto><VerboAlPassato>DomainEvent`        | `InvoiceIssuedDomainEvent`               |
| Listener                   | `<Evento senza suffisso>Listener`             | `InvoiceIssuedListener`                  |
| Port di scrittura          | `I<Aggregato>Repository`                      | `IInvoiceRepository`                     |
| Port di lettura            | `I<Aggregato>Query`                           | `IInvoiceQuery`                          |
| Port verso tool            | `I<Capacità>`                                 | `{{SampleNotifierPortName}}`, `{{SampleClockPortName}}`                 |
| Adapter                    | `<Tecnologia><Ruolo>` o `<Ruolo><Tecnologia>Adapter` | `InMemoryInvoiceRepository`, `SmtpEmailSenderAdapter` |
| Domain service             | sostantivo che esprime la politica/servizio   | `PricingPolicy`, `TaxCalculator`         |
| Controller / comando CLI   | `<Componente>Controller` / `<CasoDUso>CliCommand` | `BillingController`                  |
| Classe di test             | `<Soggetto>Test`                              | `InvoiceTest`                            |

## Vietati

- `Utils`, `Helper(s)`, `Common`, `Manager`, `Misc`, `Base` come nome di cartella o classe senza un significato preciso.
- Suffissi ridondanti: `InvoiceEntity`, `InvoiceModel` nel dominio.
- Verbi generici nei command: `UpdateInvoiceCommand` quando l'intento reale è `CancelInvoiceCommand`.
- Eventi al presente o all'imperativo: `IssueInvoiceEvent`.

{{StackNotes}}
