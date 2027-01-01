---
description: Introduce a port to an external tool and its adapter
argument-hint: <Core need> [technology/vendor]
---

The Core needs: **$ARGUMENTS**

Apply code **{{CodeLanguage}}**, comments **{{CommentsLanguage}}** and documentation **{{AiDocumentationLanguage}}** independently. Use whole words without abbreviations for all modifiable names, including files, namespaces, indexes and temporary variables. Only documented exceptions for keywords, APIs/frameworks and invariant technical contracts; no blanket acronym exemption. Do not copy abbreviated vendor names into new Core names. Commits and branches in English; no imposed conversation language.

1. Read `{{CorePath}}/Port/CLAUDE.md` and `{{InfrastructurePath}}/CLAUDE.md`.
2. **Describe the need from the Core's perspective** (e.g. "notify a customer by email", not "use SendGrid").
   Propose the port name and method signatures to the user **before** writing them.
3. Decide the location:
   - technical port or used by multiple components → `{{CorePath}}/Port/<Tool>/I<Capacità>`;
   - persistence/reading for one aggregate → the component's `Application/Repository` or `Application/Query`.
4. Signatures use only language types, Core types or DTOs defined alongside the port. **No vendor types.**
5. Create the adapter in `{{InfrastructurePath}}/<Tool>/<Vendor>/`, named role + technology.
   If the vendor library is not already a dependency, **ask for confirmation before adding it**.
6. Create a fake/stub of the port for Core tests.
{{PortStackSteps}}
7. Document the vendor choice in an ADR if it is non-trivial.

Finish with `/verifica-architettura`.
