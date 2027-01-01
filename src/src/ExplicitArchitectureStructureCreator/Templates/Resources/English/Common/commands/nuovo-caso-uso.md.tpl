---
description: Add a use case (command or query) to an existing component
argument-hint: <Componente> <command|query> <use case description>
---

Add the use case described by: **$ARGUMENTS**

## 1. Analysis (before writing code)

- Apply code **{{CodeLanguage}}**, comments **{{CommentsLanguage}}** and documentation **{{AiDocumentationLanguage}}** independently. All modifiable names, including indexes, temporary variables, files and namespaces, use whole words, never abbreviations. Only documented exceptions for keywords, APIs/frameworks and invariant technical contracts; no blanket acronym exemption. Preserve `Component`, `Command`, `DomainEvent` suffixes. Commits and branches in English; no imposed conversation language.
- Read `CLAUDE.md`, the component's `CLAUDE.md` and those in `Application/` and `Domain/`.
- Determine whether this is a **Command** (changes state) or a **Query** (reads). If ambiguous, ask.
- Choose a name expressing **intent** in ubiquitous language (`ConfirmOrder`, not `UpdateOrder`). Propose it to the user if new.
- List the involved **business rules**: they belong in Domain, not in the handler.
- If another component's data or actions are needed, **do not import it**: use a Shared Kernel event or a read-only query.

## 2. Implementation, from the center outward

1. **Domain**: add/change aggregate methods expressing intent and protecting invariants; record a domain event
   if others need to react. Write **domain tests**.
2. **Application**: in `Application/Command/<Nome>/` or `Application/Query/<Nome>/`, create Command/Query, Handler and Result.
   - Command handler: load → call domain → save → return a minimal Result.
   - Query handler: delegate to the `I<Aggregato>Query` port; never entities in the result.
3. **Port**: if a method is missing from a persistence/read port, add it, modeling it on the use case's need.
4. **Infrastructure**: implement the new method in every adapter of the port.
5. **User Interface**: expose the use case only if requested, using an adapter that builds the message and sends it to the bus.
{{UseCaseStackSteps}}

## 3. Completion

Run `/verifica-architettura`. Summarize for the user: files created, where and why, business rules introduced.
