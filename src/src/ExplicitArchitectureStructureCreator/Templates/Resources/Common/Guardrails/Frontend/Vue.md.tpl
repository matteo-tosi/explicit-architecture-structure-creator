# Standard di formattazione — frontend Vue

Il frontend di {{ProjectName}} è scritto in **Vue 3** con **TypeScript**. Lo standard obbligatorio è la **Vue Style Guide** ufficiale
(livelli "essential" e "strongly recommended"), applicata con **ESLint** (`.eslintrc.json`, `plugin:vue/vue3-recommended`)
e **Prettier** (`.prettierrc`) nel root.

## Strumento e verifica

```bash
{{FrontendFormatCommand}}
```

Per applicare le correzioni: `npx prettier --write . && npx eslint . --fix`.

## Regole chiave

- Indentazione a 2 spazi, apici singoli, punto e virgola, righe di al massimo 100 caratteri (Prettier).
- Componenti a file singolo (`.vue`) con `<script setup lang="ts">`; nome del file in `PascalCase` e composto da più parole (`HiveList.vue`).
- Composable con prefisso `use` (`useHives.ts`); props e emit tipizzati con `defineProps`/`defineEmits`.
- Ordine dei blocchi in un `.vue`: `<script>`, `<template>`, `<style scoped>`.
- Niente `v-if` insieme a `v-for` sullo stesso elemento; `:key` sempre presente nei `v-for`.
- Niente logica di business nei componenti: sono **driving adapter**; le chiamate HTTP stanno in moduli dedicati (driven adapter) dietro un'interfaccia.

## Controlli per Claude Code

1. Non disattivare regole ESLint per far passare un controllo.
2. Esegui il comando di verifica prima di consegnare e correggi ogni differenza.
3. Installare ESLint/Prettier è una nuova dipendenza di sviluppo: chiedi conferma all'utente.
4. Commenti in {{CommentsLanguage}}, nomi modificabili e messaggi tecnici in {{CodeLanguage}}, prosa documentale in {{AiDocumentationLanguage}} (vedi `LINGUA_CODICE_E_DOCUMENTAZIONE.md`).
