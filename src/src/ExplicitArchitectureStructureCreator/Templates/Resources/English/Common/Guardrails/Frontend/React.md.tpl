# Formatting standard — React frontend

The {{ProjectName}} frontend is written in **React** with **TypeScript**. The mandatory standard is defined by **ESLint**
(`.eslintrc.json`, with `react`, `react-hooks` and `@typescript-eslint` rules) and **Prettier** (`.prettierrc`) at the root.

## Tool and verification

```bash
{{FrontendFormatCommand}}
```

To apply corrections: `npx prettier --write . && npx eslint . --fix`.

## Key rules

- 2-space indentation, single quotes, semicolons, lines at most 100 characters (Prettier).
- **Functional** components with hooks only; one component per file, file name = component name in `PascalCase` (`HiveList.tsx`).
- Custom hooks prefixed with `use` (`useHives`); always follow hook rules (`react-hooks/rules-of-hooks`, `exhaustive-deps`).
- Props typed with `interface`/`type`; no unjustified `any`; `strict` enabled in `tsconfig.json`.
- No business logic in components: components are **driving adapters**; HTTP calls belong in dedicated modules (driven adapters) behind an interface.
- Local state with `useState`/`useReducer`; shared state only if needed and documented in `docs/frontend/`.

## Checks for Claude Code

1. Do not disable ESLint rules to pass a check.
2. Run verification before delivery and fix every difference.
3. Installing ESLint/Prettier adds development dependencies: ask the user for confirmation.
4. Comments in {{CommentsLanguage}}, modifiable names and technical messages in {{CodeLanguage}}, documentation prose in {{AiDocumentationLanguage}} (see `LINGUA_CODICE_E_DOCUMENTAZIONE.md`).
