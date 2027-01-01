# Standard di formattazione — frontend Angular

Il frontend di {{ProjectName}} è scritto in **Angular** con **TypeScript**. Lo standard obbligatorio è l'**Angular Style Guide** ufficiale,
applicato con **ESLint** (`.eslintrc.json`) e **Prettier** (`.prettierrc`) nel root.

## Strumento e verifica

```bash
{{FrontendFormatCommand}}
```

Per applicare le correzioni: `npx prettier --write . && npx eslint . --fix`.

## Regole chiave

- Indentazione a 2 spazi, apici singoli, punto e virgola, righe di al massimo 100 caratteri (Prettier).
- File in `kebab-case` con suffisso di ruolo: `hive-list.component.ts`, `hive.service.ts`, `authentication.guard.ts`.
- Classi in `PascalCase` con suffisso di ruolo (`HiveListComponent`); selettori dei componenti in `kebab-case` con prefisso del progetto.
- Un elemento (componente, servizio, pipe) per file; funzioni brevi, una responsabilità.
- `strict` attivo in `tsconfig.json`; niente `any` senza motivo.
- Componenti `standalone`; i template non contengono logica di business, che sta nei servizi/porte.
- Chiamate HTTP solo nei servizi (driven adapter) dietro un'interfaccia, mai nei componenti.

## Controlli per Claude Code

1. Non disattivare regole ESLint per far passare un controllo.
2. Esegui il comando di verifica prima di consegnare e correggi ogni differenza.
3. Installare ESLint/Prettier è una nuova dipendenza di sviluppo: chiedi conferma all'utente.
4. Commenti in {{CommentsLanguage}}, nomi modificabili e messaggi tecnici in {{CodeLanguage}}, prosa documentale in {{AiDocumentationLanguage}} (vedi `LINGUA_CODICE_E_DOCUMENTAZIONE.md`).
