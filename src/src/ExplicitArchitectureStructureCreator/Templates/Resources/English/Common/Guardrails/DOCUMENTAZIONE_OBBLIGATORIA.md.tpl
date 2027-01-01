# Mandatory documentation

{{ProjectName}} documentation lives in `docs/`, at the same level as `src/`, and is **part of the code**:
a change without its related documentation updated **is not finished**.

## Rule

Every change affecting behavior, structure, contracts, configuration or decisions **updates, in the same work**,
the corresponding document in the table below. If it does not exist, create it. Documentation prose is **in {{AiDocumentationLanguage}}**;
code blocks use identifiers in **{{CodeLanguage}}**, comments in **{{CommentsLanguage}}**
(see `LINGUA_CODICE_E_DOCUMENTAZIONE.md`).

## Where to document what

| I changed... | I update |
|--------------|----------|
| A domain rule, aggregate, value object | `docs/business-logic/<Nome>Component.md` |
| A use case (command, query), event or listener | `docs/business-logic/<Nome>Component.md` |
| A domain term | `docs/LINGUAGGIO_UBIQUO.md` |
| An adapter, persistence, external service integration | `docs/infrastructure/` |
| Configuration, environment variable, required secret | `docs/infrastructure/` and `docs/operations/` |
| An endpoint, CLI verb, DTO, error code | `docs/api-e-interfacce/` |
| A page, visual component, frontend routing or state | `docs/frontend/` (if present) |
| Test strategy, fixtures, test commands | `docs/testing/` |
| Build, CI pipeline, environments, release procedures | `docs/operations/` |
| An architectural decision | new ADR in `docs/adr/` |
| A structure or naming rule | `docs/architettura/` and the folder's `CLAUDE.md` |

If a change fits no row, choose or create the most appropriate category in `docs/` and add it to `docs/README.md`.

## How to write

- Describe **what** the system does and **why**, rather than copying code.
- One document per concept, with a title and short sections; relative links to other documents.
- Every document starts with `> Last updated: YYYY-MM-DD`, updated with every change.
- No silently abandoned "TODO" sections: ask the user if information is missing.

## Checks for Claude Code

1. Before declaring completion, list the `docs/` files updated (or explain why none required an update).
2. If the user asks only for code, update related documentation anyway and say so.
3. Use `/aggiorna-documentazione` for a complete check.
