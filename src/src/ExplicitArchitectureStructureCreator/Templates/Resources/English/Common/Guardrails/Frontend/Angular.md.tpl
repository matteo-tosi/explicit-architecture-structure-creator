# Formatting standard — Angular frontend

The {{ProjectName}} frontend is written in **Angular** with **TypeScript**. The mandatory standard is the official **Angular Style Guide**,
applied by **ESLint** (`.eslintrc.json`) and **Prettier** (`.prettierrc`) at the root.

## Tool and verification

```bash
{{FrontendFormatCommand}}
```

To apply corrections: `npx prettier --write . && npx eslint . --fix`.

## Key rules

- 2-space indentation, single quotes, semicolons, lines at most 100 characters (Prettier).
- `kebab-case` files with a role suffix: `hive-list.component.ts`, `hive.service.ts`, `authentication.guard.ts`.
- `PascalCase` classes with a role suffix (`HiveListComponent`); `kebab-case` component selectors with the project prefix.
- One element (component, service, pipe) per file; short functions, one responsibility.
- `strict` enabled in `tsconfig.json`; no unjustified `any`.
- `standalone` components; templates contain no business logic, which belongs in services/ports.
- HTTP calls only in services (driven adapters) behind an interface, never in components.

## Checks for Claude Code

1. Do not disable ESLint rules to pass a check.
2. Run verification before delivery and fix every difference.
3. Installing ESLint/Prettier adds development dependencies: ask the user for confirmation.
4. Comments in {{CommentsLanguage}}, modifiable names and technical messages in {{CodeLanguage}}, documentation prose in {{AiDocumentationLanguage}} (see `LINGUA_CODICE_E_DOCUMENTAZIONE.md`).
