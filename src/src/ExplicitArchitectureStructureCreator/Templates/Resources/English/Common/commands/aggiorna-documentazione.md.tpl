---
description: Check and update documentation in docs/ after a change
---

Align {{ProjectName}} documentation with the code. Scope: `$ARGUMENTS`, if specified; otherwise recent changes.

## Procedure

1. Read `docs/standard/DOCUMENTAZIONE_OBBLIGATORIA.md` and identify the document to update for each modified file
   ("Where to document what" table).
2. For each document: open it, compare it with the code and correct what is no longer true. If missing, create it in the right `docs/` folder.
3. Update the `> Last updated: YYYY-MM-DD` line in the affected documents.
4. If you created a new folder in `docs/`, add it to the table in `docs/README.md`.
5. If a new architectural decision is needed, write an ADR starting from `docs/adr/0000-template.md`.

## Rules

- Documentation prose is in **{{AiDocumentationLanguage}}**; code blocks use identifiers in **{{CodeLanguage}}**, comments in **{{CommentsLanguage}}** (`docs/standard/LINGUA_CODICE_E_DOCUMENTAZIONE.md`). Reference actual symbols, not independent translations.
- Modifiable names use whole words without abbreviations; only documented invariant API/technical-contract exceptions, no blanket acronym exemption. Commits and branches in English; no imposed conversation language.
- Do not invent: if information is missing, ask the user.
- Conclude with the `docs/` files created or modified and anything left "to be completed".
