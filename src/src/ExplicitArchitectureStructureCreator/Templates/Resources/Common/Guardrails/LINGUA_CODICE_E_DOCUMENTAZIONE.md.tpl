# Lingua del codice, dei commenti e della documentazione

Regola **non negoziabile** per {{ProjectName}}, valida per Claude Code e per chiunque lavori sul progetto.
Le tre preferenze sono **indipendenti**: non dedurre una lingua dalle altre.

## Preferenze del progetto

| Ambito | Lingua | Cosa comprende |
|--------|--------|----------------|
| Codice | **{{CodeLanguage}}** | Identificatori modificabili: classi, metodi, proprietà, parametri, variabili, costanti, file, cartelle, namespace/package e test; messaggi diagnostici, log ed eccezioni |
| Commenti | **{{CommentsLanguage}}** | `//`, `/* */`, docstring, XML doc, JSDoc, PHPDoc e Javadoc |
| Documentazione AI e di progetto | **{{AiDocumentationLanguage}}** | Tutta `docs/`, ogni `CLAUDE.md`, `README.md`, ADR e contenuto dei comandi in `.claude/commands/` |

I blocchi di codice nei documenti seguono **{{CodeLanguage}}** per gli identificatori e **{{CommentsLanguage}}** per i commenti;
la prosa che li spiega segue **{{AiDocumentationLanguage}}**. Per esempio sono ammesse sia codice inglese, commenti italiani e
documentazione inglese, sia codice italiano, commenti inglesi e documentazione italiana.
I riferimenti nei commenti e nei documenti riportano sempre il **nome effettivo del simbolo generato**, non una sua traduzione separata:
`{{SampleName}}Component`, `{{CreateSampleName}}Command`, `{{GetSampleName}}Query`, `{{SampleCreatedName}}DomainEvent`.

## Naming: parole intere, niente abbreviazioni

- Tutti gli identificatori modificabili definiti dal progetto usano **parole intere e significative** nella lingua del codice,
  compresi nomi di file, segmenti di cartella/namespace, indici e variabili temporanee.
- Usa `repository`, non `repo`; `configuration`/`configurazione`, non `config`; `message`/`messaggio`, non `msg`.
  Non usare variabili di una lettera o abbreviazioni come `id`, `Utc` o `DI` in nuovi nomi modificabili: esprimi il significato per intero.
- Non esiste un'esenzione generica per acronimi o abbreviazioni comuni. Le sole eccezioni sono **compatibilità con keyword,
  API/framework e contratti tecnici esplicitamente invarianti**: per esempio membri imposti da interfacce/override,
  `Guid`, `CancellationToken`, `DateTime.UtcNow`, `AbstractGuid.Id` e contratti di `DotNetExtensions`.
  Documenta il vincolo; non copiare un'abbreviazione di un'API in nuovi identificatori quando puoi usare una parola intera.

## Convenzioni ed eccezioni tecniche

- **Messaggi di commit e nomi dei branch restano in inglese.** Non dipendono dalle tre preferenze dei file.
- Queste regole **non impongono una lingua alla conversazione con l'utente**.
- I termini di dominio sono definiti in `docs/LINGUAGGIO_UBIQUO.md`: la spiegazione segue **{{AiDocumentationLanguage}}**,
  la colonna "Nome nel codice" segue **{{CodeLanguage}}** e riporta il simbolo reale. Se manca un termine, proponilo all'utente
  e aggiungilo al glossario prima di usarlo.
- Conserva nomi di progetto/componenti forniti dall'utente, keyword, nomi di API esterne e membri richiesti da interfacce/override.
- Conserva il vocabolario e i suffissi architetturali invarianti: `Core`, `Domain`, `Application`, `Component`, `SharedKernel`,
  `Command`, `Query`, `Repository`, `CommandHandler`, `DomainEvent` e i contratti tecnici della libreria `DotNetExtensions`.
- Non rinominare percorsi documentali e comandi stabili (`docs/architettura/`, `/nuovo-componente`, ecc.), pacchetti,
  versioni, comandi di build o regole dei formatter per tradurli.
- I dati di esempio e i testi destinati all'utente finale seguono la lingua del prodotto, non queste preferenze;
  si tengono in file di risorse, mai hardcoded nel codice. Non introdurre una quarta preferenza di scaffolding.

## Controlli per Claude Code

Prima di consegnare una modifica verifica separatamente:

1. identificatori modificabili e messaggi tecnici nella lingua **{{CodeLanguage}}**, con parole intere;
2. commenti nella lingua **{{CommentsLanguage}}**, riferiti ai simboli reali;
3. prosa documentale nella lingua **{{AiDocumentationLanguage}}**, inclusi i comandi AI, con blocchi di codice coerenti;
4. nuovi termini nel glossario, suffissi tecnici preservati ed eccezioni di compatibilità motivate;
5. messaggi di commit e branch in inglese.

Se trovi codice o documentazione già non conformi, **non riscriverli di tua iniziativa**: segnalalo all'utente e proponi la correzione.
