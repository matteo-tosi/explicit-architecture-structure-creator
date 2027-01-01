---
description: Introduce una port verso un tool esterno e il relativo adapter
argument-hint: <bisogno del core> [tecnologia/vendor]
---

Il Core ha bisogno di: **$ARGUMENTS**

Applica separatamente codice **{{CodeLanguage}}**, commenti **{{CommentsLanguage}}** e documentazione **{{AiDocumentationLanguage}}**. Usa parole intere, niente abbreviazioni in tutti i nomi modificabili, anche file, namespace, indici e variabili temporanee. Sole eccezioni: keyword, API/framework e contratti tecnici invarianti documentati; nessuna esenzione generica per acronimi. Non copiare i nomi abbreviati del vendor nei nuovi nomi del Core. Commit e branch in inglese; nessuna imposizione alla conversazione.

1. Leggi `{{CorePath}}/Port/CLAUDE.md` e `{{InfrastructurePath}}/CLAUDE.md`.
2. **Descrivi il bisogno dal punto di vista del Core** (es. "notificare un cliente via email", non "usare SendGrid").
   Proponi all'utente il nome della port e le firme dei metodi **prima** di scriverle.
3. Decidi la posizione:
   - port tecnica o usata da più componenti → `{{CorePath}}/Port/<Tool>/I<Capacità>`;
   - persistenza/lettura di un solo aggregato → `Application/Repository` o `Application/Query` del componente.
4. Firme con soli tipi del linguaggio, del Core o DTO definiti accanto alla port. **Nessun tipo del vendor.**
5. Crea l'adapter in `{{InfrastructurePath}}/<Tool>/<Vendor>/` con nome ruolo + tecnologia.
   Se la libreria del vendor non è già tra le dipendenze, **chiedi conferma prima di aggiungerla**.
6. Crea un fake/stub della port per i test del Core.
{{PortStackSteps}}
7. Documenta la scelta di vendor in un ADR se non è banale.

Chiudi con `/verifica-architettura`.
