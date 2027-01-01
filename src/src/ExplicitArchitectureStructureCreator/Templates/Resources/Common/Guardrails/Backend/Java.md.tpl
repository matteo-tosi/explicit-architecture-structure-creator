# Standard di formattazione — backend Java

Il backend di {{ProjectName}} è scritto in **Java**. Lo standard obbligatorio è la **Google Java Style Guide**,
verificata con **Checkstyle** tramite `checkstyle.xml` nel root e applicata con **Spotless** (google-java-format).

## Strumento e verifica

```bash
{{FormatCommand}}
```

Per applicare le correzioni: `mvn spotless:apply` (Maven) oppure `gradle spotlessApply` (Gradle).
Il plugin va dichiarato nel `pom.xml` / `build.gradle` del progetto: aggiungerlo è una modifica di dipendenze, chiedi conferma all'utente.

## Regole chiave

- Indentazione a 2 spazi, righe di al massimo 100 caratteri, parentesi graffe sulla stessa riga (K&R).
- `PascalCase` per classi e interfacce, `camelCase` per metodi e variabili, `UPPER_SNAKE_CASE` per le costanti `static final`.
- Package in minuscolo, senza underscore, = percorso delle cartelle; un tipo pubblico per file.
- Import espliciti, nessun `import x.*`; ordine ASCII.
- Annotazione `@Override` sempre presente; `final` per campi che non cambiano.
- Javadoc in {{CommentsLanguage}} su classi e metodi pubblici non ovvi.

## Controlli per Claude Code

1. Non disattivare regole in `checkstyle.xml` per far passare un controllo.
2. Esegui il comando di verifica prima di consegnare e correggi ogni differenza.
