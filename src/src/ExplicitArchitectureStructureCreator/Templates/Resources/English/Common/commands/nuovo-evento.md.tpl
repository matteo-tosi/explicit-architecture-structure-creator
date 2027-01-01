---
description: Make a component react to a fact that occurred in another component through an event
argument-hint: <ComponenteEmittente> <fact that occurred> -> <ComponenteRicevente> <reaction>
---

Connect components through an event: **$ARGUMENTS**

Apply code **{{CodeLanguage}}**, comments **{{CommentsLanguage}}** and documentation **{{AiDocumentationLanguage}}** independently. All modifiable names use whole words without abbreviations, including indexes, temporary variables, files and namespaces. Only documented exceptions for keywords, APIs/frameworks and invariant technical contracts; no blanket acronym exemption. Preserve `Component`, `Command`, `DomainEvent` suffixes. Commits and branches in English; no imposed conversation language.

1. Read `{{CorePath}}/SharedKernel/CLAUDE.md` and both components' `CLAUDE.md` files.
2. Check that an event is genuinely needed (decoupling components, non-urgent asynchronous work, auditing). If not, tell the user.
3. **Event** in `{{CorePath}}/SharedKernel/Component/<Emittente>Component/DomainEvent/<Oggetto><VerboAlPassato>DomainEvent`:
   typed identifiers, value objects and simple types only. Never entities. Put any new identifiers in Shared Kernel.
4. **Emission**: the emitting aggregate's domain method records the event; the repository publishes it after saving.
5. **Reaction**: in the receiving component, create `Application/Listener/<Evento>Listener` that constructs a **Command of its own
   component** and sends it to the bus. The listener contains no business logic.
6. The receiving component **imports nothing** from the emitting component: only Shared Kernel.
7. Update the "Events" section in both components' `CLAUDE.md` cards.
{{EventStackSteps}}

Finish with `/verifica-architettura`.
