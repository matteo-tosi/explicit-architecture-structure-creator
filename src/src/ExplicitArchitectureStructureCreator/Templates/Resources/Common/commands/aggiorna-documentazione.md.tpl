---
description: Verifica e aggiorna la documentazione in docs/ dopo una modifica
---

Allinea la documentazione di {{ProjectName}} al codice. Ambito: `$ARGUMENTS` se indicato, altrimenti le modifiche recenti.

## Procedura

1. Leggi `docs/standard/DOCUMENTAZIONE_OBBLIGATORIA.md` e individua, per ogni file modificato, il documento da aggiornare
   (tabella "Dove documento cosa").
2. Per ogni documento: aprilo, confrontalo con il codice e correggi ciò che non è più vero. Se non esiste, crealo nella cartella giusta di `docs/`.
3. Aggiorna la riga `> Ultimo aggiornamento: AAAA-MM-GG` dei documenti toccati.
4. Se hai creato una nuova cartella in `docs/`, aggiungila alla tabella di `docs/README.md`.
5. Se serve una decisione architetturale nuova, scrivi un ADR partendo da `docs/adr/0000-template.md`.

## Regole

- La prosa documentale è in **{{AiDocumentationLanguage}}**; nei blocchi di codice identificatori in **{{CodeLanguage}}**, commenti in **{{CommentsLanguage}}** (`docs/standard/LINGUA_CODICE_E_DOCUMENTAZIONE.md`). Riporta i simboli reali, non traduzioni indipendenti.
- I nomi modificabili usano parole intere, niente abbreviazioni; sole eccezioni API/contratti tecnici invarianti documentati, nessuna esenzione generica per acronimi. Commit e branch in inglese; nessuna imposizione alla conversazione.
- Non inventare: se un'informazione manca, chiedila all'utente.
- Concludi con l'elenco dei file di `docs/` creati o modificati e di ciò che hai lasciato "da compilare".
