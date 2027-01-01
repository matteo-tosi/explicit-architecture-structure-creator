# Standard di formattazione — backend C#

Il backend di {{ProjectName}} è scritto in **C#**. Lo stile è definito da `.editorconfig` (nel root) e da `Directory.Build.props`.

## Strumento e verifica

```bash
{{FormatCommand}}
```

Per applicare le correzioni: stesso comando senza `--verify-no-changes`.

## Regole chiave

- Indentazione a 4 spazi, parentesi graffe su riga propria (Allman), un tipo per file, namespace = percorso delle cartelle.
- `PascalCase` per tipi, metodi, proprietà; `camelCase` per parametri e variabili locali; campi privati `_camelCase`; costanti `UPPER_SNAKE_CASE`.
- Interfacce con prefisso tecnico `I`; `CancellationToken` come ultimo parametro dei metodi asincroni. Nomi modificabili con parole intere, niente abbreviazioni: un suffisso abbreviato come `Async` si conserva solo se imposto da un contratto API/interfaccia/override esterno, non come eccezione generale.
- `this.` per membri dell'istanza, come imposta `.editorconfig`.
- Nullable reference types attivi: nessun `!` per zittire il compilatore senza motivo.
- Classi `sealed` di default; `public` solo ciò che serve fuori dal progetto.
- Commenti XML doc (`///`) in {{CommentsLanguage}} sui tipi e membri pubblici non ovvi.

## Controlli per Claude Code

1. Non modificare `.editorconfig` per far passare un controllo di stile.
2. Esegui il comando di verifica prima di consegnare e correggi ogni differenza.
3. Segui lo stile dei file circostanti quando l'`.editorconfig` non copre il caso.
