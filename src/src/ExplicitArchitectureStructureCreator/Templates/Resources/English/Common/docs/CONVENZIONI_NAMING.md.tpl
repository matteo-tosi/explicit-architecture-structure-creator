# Naming conventions — {{ProjectName}}

Every element's name must communicate **what** it represents in the domain and **its role** in the architecture.
Domain terms come from [`docs/LINGUAGGIO_UBIQUO.md`](../LINGUAGGIO_UBIQUO.md).
Modifiable identifiers follow **{{CodeLanguage}}**, comments **{{CommentsLanguage}}** and documentation prose **{{AiDocumentationLanguage}}**: independent preferences (see `../standard/LINGUA_CODICE_E_DOCUMENTAZIONE.md`).
Examples do not authorize translating keywords, external APIs or invariant technical suffixes: preserve `Component`, `Command`, `DomainEvent` and architectural contracts.

## Whole words, no abbreviations

- Classes, methods, properties, parameters, variables, constants, tests, files and modifiable namespace/folder segments use **meaningful whole words** in the selected language.
- Use `repository`, not `repo`; `configuration`/`configurazione`, not `config`; `message`/`messaggio`, not `msg`. Indexes and temporary variables must also be descriptive: no one-letter names.
- Do not introduce abbreviations such as `id`, `Utc` or `DI` into modifiable names: spell out the meaning. There is no blanket exemption for common acronyms.
- Only exceptions: keywords, API/framework-required names, interfaces/overrides and explicitly invariant technical contracts (for example `Guid`, `DateTime.UtcNow`, `AbstractGuid.Id`, `CancellationToken`, technical interface prefix `I`; an abbreviated method name only when required by an external interface/override). Document the compatibility constraint and do not copy it into new names when whole words can be used.
- Table conventions apply to technical roles; domain terms use the actual glossary name. Generated examples: `{{SampleName}}Component`, `{{CreateSampleName}}Command`, `{{GetSampleName}}Query`, `{{SampleCreatedName}}DomainEvent`.
- Commit messages and branch names remain in English; these rules do not impose a conversation language.

## Folders

| Element | Convention | Example |
|---------|------------|---------|
| Component | `<Nome>Component` | `BillingComponent` |
| Aggregate | `<Aggregato>Aggregate` | `InvoiceAggregate` |
| Use case | one folder per use case | `Command/IssueInvoice/`, `Query/GetInvoice/` |
| Tool / vendor | `<Tool>/<Vendor>` | `EmailSender/Smtp/`, `Persistence/EfCore/` |

## Types

| Role | Convention | Example |
|------|------------|---------|
| Entity / aggregate root | domain noun, **without** a suffix | `Invoice` |
| Value object | domain noun | `Money`, `Email` |
| Typed identifier | `<Entità><IdentificatorePerIntero>` (existing invariant contracts retain their required names) | `{{SampleIdentifierName}}` |
| Command | `<Verbo><Oggetto>Command` (intent, imperative) | `IssueInvoiceCommand` |
| Command handler | `<Command>Handler` | `IssueInvoiceCommandHandler` |
| Command result | `<Verbo><Oggetto>CommandResult` | `IssueInvoiceCommandResult` |
| Query | `<Lettura><Oggetto>Query` | `{{GetSampleName}}Query` |
| Query handler / result | `<Query>Handler` / `<Query>Result` | `GetInvoiceQueryHandler` |
| Domain event | `<Oggetto><VerboAlPassato>DomainEvent` | `InvoiceIssuedDomainEvent` |
| Listener | `<Evento senza suffisso>Listener` | `InvoiceIssuedListener` |
| Write port | `I<Aggregato>Repository` | `IInvoiceRepository` |
| Read port | `I<Aggregato>Query` | `IInvoiceQuery` |
| Tool port | `I<Capacità>` | `{{SampleNotifierPortName}}`, `{{SampleClockPortName}}` |
| Adapter | `<Tecnologia><Ruolo>` or `<Ruolo><Tecnologia>Adapter` | `InMemoryInvoiceRepository`, `SmtpEmailSenderAdapter` |
| Domain service | noun expressing policy/service | `PricingPolicy`, `TaxCalculator` |
| Controller / CLI command | `<Componente>Controller` / `<CasoDUso>CliCommand` | `BillingController` |
| Test class | `<Soggetto>Test` | `InvoiceTest` |

## Forbidden

- `Utils`, `Helper(s)`, `Common`, `Manager`, `Misc`, `Base` as folder or class names without a precise meaning.
- Redundant suffixes: `InvoiceEntity`, `InvoiceModel` in the domain.
- Generic command verbs: `UpdateInvoiceCommand` when the actual intent is `CancelInvoiceCommand`.
- Present-tense or imperative events: `IssueInvoiceEvent`.

{{StackNotes}}
