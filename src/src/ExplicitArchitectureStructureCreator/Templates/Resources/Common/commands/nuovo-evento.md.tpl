---
description: Fa reagire un componente a un fatto avvenuto in un altro componente tramite evento
argument-hint: <ComponenteEmittente> <fatto avvenuto> -> <ComponenteRicevente> <reazione>
---

Collega i componenti tramite evento: **$ARGUMENTS**

Applica separatamente codice **{{CodeLanguage}}**, commenti **{{CommentsLanguage}}** e documentazione **{{AiDocumentationLanguage}}**. Tutti i nomi modificabili usano parole intere, niente abbreviazioni, anche indici, variabili temporanee, file e namespace. Sole eccezioni: keyword, API/framework e contratti tecnici invarianti documentati; nessuna esenzione generica per acronimi. Conserva i suffissi `Component`, `Command`, `DomainEvent`. Commit e branch in inglese; nessuna imposizione alla conversazione.

1. Leggi `{{CorePath}}/SharedKernel/CLAUDE.md` e il `CLAUDE.md` dei due componenti.
2. Verifica che serva davvero un evento (disaccoppiare componenti, lavoro asincrono non urgente, audit). Se no, dillo all'utente.
3. **Evento** in `{{CorePath}}/SharedKernel/Component/<Emittente>Component/DomainEvent/<Oggetto><VerboAlPassato>DomainEvent`:
   solo ID tipizzati, value object e tipi semplici. Mai entità. Se servono ID nuovi, mettili nello Shared Kernel.
4. **Emissione**: il metodo di dominio dell'aggregato emittente registra l'evento; il repository lo pubblica dopo il salvataggio.
5. **Reazione**: nel componente ricevente crea `Application/Listener/<Evento>Listener` che costruisce un **Command del proprio
   componente** e lo invia al bus. Il listener non contiene logica di business.
6. Il componente ricevente **non importa nulla** dell'emittente: solo Shared Kernel.
7. Aggiorna la sezione "Eventi" nelle schede `CLAUDE.md` di entrambi i componenti.
{{EventStackSteps}}

Chiudi con `/verifica-architettura`.
