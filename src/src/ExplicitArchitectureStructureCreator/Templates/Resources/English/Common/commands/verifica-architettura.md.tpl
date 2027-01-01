---
description: Verify that code follows Explicit Architecture rules
---

Verify the architecture of {{ProjectName}}{{VerifyScope}}.

## 1. Automatic checks

{{VerifyCommands}}

If anything fails, **fix the code**, not the architectural tests.

## 2. Manual review (recent changes or `$ARGUMENTS`, if specified)

For every modified file, verify and report in a `file | rule | outcome | correction` table:

1. Is it in the correct layer and component (see "Where does the code belong?" in `CLAUDE.md`)?
2. In Core: no references to Infrastructure, UserInterface, vendor libraries or other components?
3. In Domain: no references to Application, repositories or ports?
4. Handlers and adapters without business rules? Controllers only constructing commands/queries?
5. Commands return no read data; queries do not change state or return entities?
6. Events in Shared Kernel, past tense, without complete entities?
7. Ports modeled on Core needs rather than the library?
8. Names comply with `docs/architettura/CONVENZIONI_NAMING.md` and ubiquitous language? Whole words, no abbreviations (including indexes, temporary variables, files and namespaces), only documented invariant API/technical-contract exceptions and no blanket acronym exemption? No `Utils`/`Helper`/`Common`?
9. Tests added for new domain rules and use cases?
10. Code **{{CodeLanguage}}**, comments **{{CommentsLanguage}}**, documentation **{{AiDocumentationLanguage}}** checked independently, including document code blocks (`docs/standard/LINGUA_CODICE_E_DOCUMENTAZIONE.md`)? Commits and branches in English, without imposing a conversation language?
11. Related documents in `docs/` updated (`docs/standard/DOCUMENTAZIONE_OBBLIGATORIA.md`)?
12. Code formatting verification run successfully (`docs/standard/`)?

Conclude with the violations found (or "no violations") and the corrections applied.
