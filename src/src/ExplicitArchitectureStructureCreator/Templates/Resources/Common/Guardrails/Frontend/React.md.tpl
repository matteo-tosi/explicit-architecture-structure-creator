# Standard di formattazione — frontend React

Il frontend di {{ProjectName}} è scritto in **React** con **TypeScript**. Lo standard obbligatorio è dato da **ESLint**
(`.eslintrc.json`, con le regole `react`, `react-hooks` e `@typescript-eslint`) e **Prettier** (`.prettierrc`) nel root.

## Strumento e verifica

```bash
{{FrontendFormatCommand}}
```

Per applicare le correzioni: `npx prettier --write . && npx eslint . --fix`.

## Regole chiave

- Indentazione a 2 spazi, apici singoli, punto e virgola, righe di al massimo 100 caratteri (Prettier).
- Solo componenti **funzionali** con hook; un componente per file, nome del file = nome del componente in `PascalCase` (`HiveList.tsx`).
- Hook personalizzati con prefisso `use` (`useHives`); rispetta sempre le regole degli hook (`react-hooks/rules-of-hooks`, `exhaustive-deps`).
- Props tipizzate con `interface`/`type`; niente `any` senza motivo; `strict` attivo in `tsconfig.json`.
- Niente logica di business nei componenti: i componenti sono **driving adapter**; le chiamate HTTP stanno in moduli dedicati (driven adapter) dietro un'interfaccia.
- Stato locale con `useState`/`useReducer`; stato condiviso solo se serve e documentato in `docs/frontend/`.

## Controlli per Claude Code

1. Non disattivare regole ESLint per far passare un controllo.
2. Esegui il comando di verifica prima di consegnare e correggi ogni differenza.
3. Installare ESLint/Prettier è una nuova dipendenza di sviluppo: chiedi conferma all'utente.
4. Commenti in {{CommentsLanguage}}, nomi modificabili e messaggi tecnici in {{CodeLanguage}}, prosa documentale in {{AiDocumentationLanguage}} (vedi `LINGUA_CODICE_E_DOCUMENTAZIONE.md`).
