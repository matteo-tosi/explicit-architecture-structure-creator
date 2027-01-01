---
description: Verifica che il codice rispetti le regole dell'Explicit Architecture
---

Verifica l'architettura di {{ProjectName}}{{VerifyScope}}.

## 1. Controlli automatici

{{VerifyCommands}}

Se qualcosa fallisce, **correggi il codice**, non i test architetturali.

## 2. Revisione manuale (sulle modifiche recenti o su `$ARGUMENTS` se indicato)

Per ogni file modificato verifica e riporta in una tabella `file | regola | esito | correzione`:

1. È nel layer e nel componente corretti (vedi tabella "Dove metto il codice?" in `CLAUDE.md`)?
2. Nel Core: nessun riferimento a Infrastructure, UserInterface, librerie di vendor o altri componenti?
3. Nel Domain: nessun riferimento ad Application, repository o port?
4. Handler e adapter senza regole di business? Controller che costruiscono solo command/query?
5. Command che non restituiscono dati di lettura; query che non modificano stato e non restituiscono entità?
6. Eventi nello Shared Kernel, al passato, senza entità complete?
7. Port modellate sui bisogni del Core e non sulla libreria?
8. Nomi conformi a `docs/architettura/CONVENZIONI_NAMING.md` e al linguaggio ubiquo? Parole intere, niente abbreviazioni (anche indici, variabili temporanee, file e namespace), sole eccezioni API/contratti tecnici invarianti documentati e nessuna esenzione generica per acronimi? Nessun `Utils`/`Helper`/`Common`?
9. Test aggiunti per le nuove regole di dominio e i nuovi casi d'uso?
10. Codice **{{CodeLanguage}}**, commenti **{{CommentsLanguage}}**, documentazione **{{AiDocumentationLanguage}}** verificati separatamente, inclusi i blocchi di codice documentali (`docs/standard/LINGUA_CODICE_E_DOCUMENTAZIONE.md`)? Commit e branch in inglese, senza imposizioni alla conversazione?
11. Documenti di `docs/` collegati alla modifica aggiornati (`docs/standard/DOCUMENTAZIONE_OBBLIGATORIA.md`)?
12. Verifica di formattazione del codice eseguita e verde (`docs/standard/`)?

Concludi con l'elenco delle violazioni trovate (o "nessuna violazione") e le correzioni applicate.
