# Standard di formattazione — backend Python

Il backend di {{ProjectName}} è scritto in **Python**. Lo standard obbligatorio è **PEP 8** (stile) e **PEP 257** (docstring),
applicato con **ruff** tramite la sezione `[tool.ruff]` di `pyproject.toml` nel root.

## Strumento e verifica

```bash
pip install ruff
{{FormatCommand}}
```

Installa una tantum, previa conferma dell'utente. Per applicare le correzioni: `ruff format . && ruff check . --fix`.

## Regole chiave

- Indentazione a 4 spazi, righe di al massimo 100 caratteri (configurato in `pyproject.toml`).
- `snake_case` per funzioni, metodi, variabili e moduli; `PascalCase` per le classi; `UPPER_SNAKE_CASE` per le costanti.
- Type hint su parametri e ritorni di ogni funzione pubblica.
- Import ordinati (stdlib, terze parti, locali) e senza `import *`.
- Docstring in {{CommentsLanguage}} sulle classi e funzioni pubbliche non ovvie.
- Package = percorso delle cartelle; un `__init__.py` per ogni package.

## Controlli per Claude Code

1. Non disattivare regole in `pyproject.toml` per far passare un controllo.
2. Esegui il comando di verifica prima di consegnare e correggi ogni differenza.
3. Aggiungere `ruff` è una nuova dipendenza di sviluppo: chiedi conferma all'utente.
