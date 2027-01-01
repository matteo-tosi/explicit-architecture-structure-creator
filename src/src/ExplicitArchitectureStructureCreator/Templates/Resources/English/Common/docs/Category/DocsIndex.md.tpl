# {{ProjectName}} documentation

> Last updated: {{Date}}

**Rule:** documentation is part of the code. Every change updates its related documents in the same work
(`standard/DOCUMENTAZIONE_OBBLIGATORIA.md`). Documentation prose follows **{{AiDocumentationLanguage}}**;
code **{{CodeLanguage}}** and comments **{{CommentsLanguage}}**, including document code blocks.

## Index

| Folder | Contents |
|--------|----------|
| `architettura/` | Explicit Architecture theory, naming conventions, verification tools |
| `adr/` | Architectural decisions (one per file) |
| `business-logic/` | Components, domain rules, use cases, events |
| `infrastructure/` | Adapters, persistence, configuration, external integrations |
| `api-e-interfacce/` | API and CLI contracts, DTOs, error codes |
{{FrontendDocsRow}}| `testing/` | Test strategy, fixtures, how to run tests |
| `operations/` | Build, CI, environments, releases, runbooks |
| `standard/` | Guardrails: language, documentation, code formatting ({{BackendName}}{{FrontendSuffix}}) |
| `LINGUAGGIO_UBIQUO.md` | Domain glossary (explanations in {{AiDocumentationLanguage}} and actual code names in {{CodeLanguage}}) |

If a change fits no folder, create a suitable one and add it to this table.
