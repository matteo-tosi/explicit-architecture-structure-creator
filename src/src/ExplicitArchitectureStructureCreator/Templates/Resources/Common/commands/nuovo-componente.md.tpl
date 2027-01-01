---
description: Crea un nuovo componente (bounded context) rispettando l'Explicit Architecture
argument-hint: <NomeComponente> [descrizione dello scopo]
---

Crea il nuovo componente **$ARGUMENTS** in {{ProjectName}}.

Prima di iniziare:
- Applica separatamente codice **{{CodeLanguage}}**, commenti **{{CommentsLanguage}}** e documentazione **{{AiDocumentationLanguage}}**. Usa parole intere nei nomi modificabili (anche file, namespace, indici e variabili temporanee), mai abbreviazioni; sole eccezioni per keyword, API/framework e contratti tecnici invarianti documentati. Nessuna esenzione generica per acronimi. Commit e branch in inglese; nessuna imposizione alla conversazione.
1. Leggi `CLAUDE.md`, `{{CorePath}}/Component/CLAUDE.md` e `docs/adr/0001-scelte-architetturali.md`.
2. Verifica che il nome sia un termine di dominio al singolare in PascalCase (es. `Billing`). Se non lo è o se un componente
   simile esiste già, **fermati e chiedi** all'utente.
3. Se lo scopo del componente non è chiaro dagli argomenti, chiedilo all'utente prima di creare file.

Poi crea, seguendo esattamente le convenzioni di `docs/architettura/CONVENZIONI_NAMING.md`:
1. `{{CorePath}}/Component/<Nome>Component/` con `Application/{Command,Query,Listener,Repository}/` e `Domain/`,
   copiando la struttura (non il contenuto di dominio) di un componente esistente.
2. `{{CorePath}}/Component/<Nome>Component/CLAUDE.md` (scheda del componente) con lo scopo compilato, e i `CLAUDE.md`
   di `Application/` e `Domain/` presi da un componente esistente sostituendo il nome.
3. `{{CorePath}}/SharedKernel/Component/<Nome>Component/` (vuota finché non servono ID o eventi condivisi).
4. La cartella speculare dei test in `{{TestsPath}}`.
{{NewComponentStackSteps}}
5. Aggiungi i termini nuovi a `docs/LINGUAGGIO_UBIQUO.md`.

Non creare entità, command o query "di esempio" se l'utente non li ha chiesti.
Chiudi eseguendo i controlli descritti in `/verifica-architettura` e riporta l'esito.
