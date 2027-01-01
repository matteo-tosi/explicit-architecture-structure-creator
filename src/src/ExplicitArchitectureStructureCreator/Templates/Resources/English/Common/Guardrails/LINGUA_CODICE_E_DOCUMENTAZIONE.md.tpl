# Code, comments and documentation language

A **non-negotiable** rule for {{ProjectName}}, applying to Claude Code and everyone working on the project.
The three preferences are **independent**: never infer one language from another.

## Project preferences

| Scope | Language | Includes |
|-------|----------|----------|
| Code | **{{CodeLanguage}}** | Modifiable identifiers: classes, methods, properties, parameters, variables, constants, files, folders, namespaces/packages and tests; diagnostic, log and exception messages |
| Comments | **{{CommentsLanguage}}** | `//`, `/* */`, docstrings, XML doc, JSDoc, PHPDoc and Javadoc |
| AI and project documentation | **{{AiDocumentationLanguage}}** | All of `docs/`, every `CLAUDE.md`, `README.md`, ADR and command content in `.claude/commands/` |

Document code blocks follow **{{CodeLanguage}}** for identifiers and **{{CommentsLanguage}}** for comments;
explanatory prose follows **{{AiDocumentationLanguage}}**. For example, English code, Italian comments and English
documentation is valid, as is Italian code, English comments and Italian documentation.
References in comments and documents always use the **actual generated symbol name**, not an independent translation:
`{{SampleName}}Component`, `{{CreateSampleName}}Command`, `{{GetSampleName}}Query`, `{{SampleCreatedName}}DomainEvent`.

## Naming: whole words, no abbreviations

- All project-defined modifiable identifiers use **meaningful whole words** in the code language,
  including file names, folder/namespace segments, indexes and temporary variables.
- Use `repository`, not `repo`; `configuration`/`configurazione`, not `config`; `message`/`messaggio`, not `msg`.
  Do not use one-letter variables or abbreviations such as `id`, `Utc` or `DI` in new modifiable names: spell out the meaning.
- There is no blanket exemption for common acronyms or abbreviations. The only exceptions are **compatibility with keywords,
  APIs/frameworks and explicitly invariant technical contracts**: for example interface/override-required members,
  `Guid`, `CancellationToken`, `DateTime.UtcNow`, `AbstractGuid.Id` and `DotNetExtensions` contracts.
  Document the constraint; do not copy an API abbreviation into new identifiers when a whole word can be used.

## Conventions and technical exceptions

- **Commit messages and branch names remain in English.** They do not depend on the three file preferences.
- These rules **do not impose a language on conversation with the user**.
- Domain terms are defined in `docs/LINGUAGGIO_UBIQUO.md`: explanations follow **{{AiDocumentationLanguage}}**,
  the "Code name" column follows **{{CodeLanguage}}** and contains the actual symbol. If a term is missing, propose it to the user
  and add it to the glossary before using it.
- Preserve user-supplied project/component names, keywords, external API names and interface/override-required members.
- Preserve invariant architectural vocabulary and suffixes: `Core`, `Domain`, `Application`, `Component`, `SharedKernel`,
  `Command`, `Query`, `Repository`, `CommandHandler`, `DomainEvent` and the `DotNetExtensions` library's technical contracts.
- Do not rename stable documentation paths and commands (`docs/architettura/`, `/nuovo-componente`, etc.), packages,
  versions, build commands or formatter rules to translate them.
- Sample data and end-user texts follow the product language, not these preferences;
  keep them in resource files, never hardcoded in code. Do not introduce a fourth scaffolding preference.

## Checks for Claude Code

Before delivering a change, verify independently:

1. modifiable identifiers and technical messages in **{{CodeLanguage}}**, using whole words;
2. comments in **{{CommentsLanguage}}**, referencing actual symbols;
3. documentation prose in **{{AiDocumentationLanguage}}**, including AI commands, with consistent code blocks;
4. new terms in the glossary, technical suffixes preserved and compatibility exceptions justified;
5. commit messages and branches in English.

If existing code or documentation is non-compliant, **do not rewrite it on your own initiative**: report it to the user and propose a correction.
