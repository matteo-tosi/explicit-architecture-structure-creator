# {{FrontendName}} frontend — rules

The {{ProjectName}} web frontend lives here: a **driving adapter** that starts Core use cases through the backend.
The rules in `../CLAUDE.md` (User Interface) apply, together with the following.

## Rules

- No business logic: the frontend validates input **format**, sends the request to the backend and shows the result.
- HTTP calls to the backend are **driven adapters**: dedicated modules/services behind an interface, never inside visual components.
- Frontend DTOs are separate from domain entities and mirror the contracts documented in `docs/api-e-interfacce/`.
- End-user text belongs in resource/translation files, not in markup or code.

## Guardrails

- Formatting standard: `docs/standard/CODICE_FRONTEND_{{FrontendNameUpper}}.md`.
- Verification: `{{FrontendFormatCommand}}` — run it before delivery.
- Code and names in **{{CodeLanguage}}**, comments in **{{CommentsLanguage}}**, documentation prose in **{{AiDocumentationLanguage}}**: independent preferences (`docs/standard/LINGUA_CODICE_E_DOCUMENTAZIONE.md`). Whole words in modifiable names, no abbreviations; only invariant API/technical-contract exceptions, no blanket acronym exemption. Commits and branches in English; no imposed conversation language.
- Every page, shared component or routing/state change updates `docs/frontend/`.

## Structure

The frontend project is not generated: create it using the framework's official tool (after user confirmation, because it installs dependencies)
and place it in this folder. Then remove `.gitkeep`.
