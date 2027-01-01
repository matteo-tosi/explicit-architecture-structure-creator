# Documentazione di {{ProjectName}}

> Ultimo aggiornamento: {{Date}}

**Regola:** la documentazione è parte del codice. Ogni modifica aggiorna, nello stesso lavoro, i documenti che la riguardano
(`standard/DOCUMENTAZIONE_OBBLIGATORIA.md`). La prosa documentale segue **{{AiDocumentationLanguage}}**; il codice **{{CodeLanguage}}** e i commenti **{{CommentsLanguage}}**, anche nei blocchi dei documenti.

## Indice

| Cartella | Contenuto |
|----------|-----------|
| `architettura/` | Teoria dell'Explicit Architecture, convenzioni di naming, strumenti di controllo |
| `adr/` | Decisioni architetturali (una per file) |
| `business-logic/` | Componenti, regole di dominio, casi d'uso, eventi |
| `infrastructure/` | Adapter, persistenza, configurazione, integrazioni esterne |
| `api-e-interfacce/` | Contratti delle API e della CLI, DTO, codici d'errore |
{{FrontendDocsRow}}| `testing/` | Strategia di test, fixture, come eseguire i test |
| `operations/` | Build, CI, ambienti, rilascio, runbook |
| `standard/` | Guardrail: lingua, documentazione, formattazione del codice ({{BackendName}}{{FrontendSuffix}}) |
| `LINGUAGGIO_UBIQUO.md` | Glossario del dominio (spiegazione in {{AiDocumentationLanguage}} e nome reale nel codice in {{CodeLanguage}}) |

Se una modifica non rientra in nessuna cartella, creane una adatta e aggiungila a questa tabella.
