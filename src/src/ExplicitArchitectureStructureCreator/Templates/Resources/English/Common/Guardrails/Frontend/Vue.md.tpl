# Formatting standard — Vue frontend

The {{ProjectName}} frontend is written in **Vue 3** with **TypeScript**. The mandatory standard is the official **Vue Style Guide**
("essential" and "strongly recommended" levels), applied by **ESLint** (`.eslintrc.json`, `plugin:vue/vue3-recommended`)
and **Prettier** (`.prettierrc`) at the root.

## Tool and verification

```bash
{{FrontendFormatCommand}}
```

To apply corrections: `npx prettier --write . && npx eslint . --fix`.

## Key rules

- 2-space indentation, single quotes, semicolons, lines at most 100 characters (Prettier).
- Single-file components (`.vue`) with `<script setup lang="ts">`; `PascalCase` file names containing multiple words (`HiveList.vue`).
- Composables prefixed with `use` (`useHives.ts`); typed props and emits using `defineProps`/`defineEmits`.
- Block order in a `.vue` file: `<script>`, `<template>`, `<style scoped>`.
- No `v-if` together with `v-for` on the same element; always include `:key` in `v-for`.
- No business logic in components: they are **driving adapters**; HTTP calls belong in dedicated modules (driven adapters) behind an interface.

## Checks for Claude Code

1. Do not disable ESLint rules to pass a check.
2. Run verification before delivery and fix every difference.
3. Installing ESLint/Prettier adds development dependencies: ask the user for confirmation.
4. Comments in {{CommentsLanguage}}, modifiable names and technical messages in {{CodeLanguage}}, documentation prose in {{AiDocumentationLanguage}} (see `LINGUA_CODICE_E_DOCUMENTAZIONE.md`).
