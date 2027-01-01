---
description: Create a new component (bounded context) following Explicit Architecture
argument-hint: <NomeComponente> [purpose description]
---

Create the new component **$ARGUMENTS** in {{ProjectName}}.

Before starting:
- Apply code **{{CodeLanguage}}**, comments **{{CommentsLanguage}}** and documentation **{{AiDocumentationLanguage}}** independently. Use whole words in modifiable names (including files, namespaces, indexes and temporary variables), never abbreviations; only documented exceptions for keywords, APIs/frameworks and invariant technical contracts. No blanket acronym exemption. Commits and branches in English; no imposed conversation language.
1. Read `CLAUDE.md`, `{{CorePath}}/Component/CLAUDE.md` and `docs/adr/0001-scelte-architetturali.md`.
2. Check that the name is a singular domain term in PascalCase (e.g. `Billing`). If not, or if a similar component already exists, **stop and ask** the user.
3. If the component's purpose is unclear from the arguments, ask the user before creating files.

Then create, following `docs/architettura/CONVENZIONI_NAMING.md` exactly:
1. `{{CorePath}}/Component/<Nome>Component/` with `Application/{Command,Query,Listener,Repository}/` and `Domain/`,
   copying an existing component's structure (not its domain content).
2. `{{CorePath}}/Component/<Nome>Component/CLAUDE.md` (component card) with its purpose completed, and the `CLAUDE.md`
   files for `Application/` and `Domain/` from an existing component, replacing the name.
3. `{{CorePath}}/SharedKernel/Component/<Nome>Component/` (empty until shared identifiers or events are needed).
4. The matching test folder in `{{TestsPath}}`.
{{NewComponentStackSteps}}
5. Add new terms to `docs/LINGUAGGIO_UBIQUO.md`.

Do not create "sample" entities, commands or queries unless the user requested them.
Finish by running the checks described in `/verifica-architettura` and report the outcome.
