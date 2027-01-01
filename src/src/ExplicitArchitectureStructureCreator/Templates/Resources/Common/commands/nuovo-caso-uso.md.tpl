---
description: Aggiunge un caso d'uso (command o query) a un componente esistente
argument-hint: <Componente> <command|query> <descrizione del caso d'uso>
---

Aggiungi il caso d'uso descritto da: **$ARGUMENTS**

## 1. Analisi (prima di scrivere codice)

- Applica separatamente codice **{{CodeLanguage}}**, commenti **{{CommentsLanguage}}** e documentazione **{{AiDocumentationLanguage}}**. Tutti i nomi modificabili, anche indici, variabili temporanee, file e namespace, usano parole intere, mai abbreviazioni. Sole eccezioni: keyword, API/framework e contratti tecnici invarianti documentati; nessuna esenzione generica per acronimi. Conserva i suffissi `Component`, `Command`, `DomainEvent`. Commit e branch in inglese; nessuna imposizione alla conversazione.

- Leggi `CLAUDE.md`, il `CLAUDE.md` del componente e quelli di `Application/` e `Domain/`.
- Stabilisci se è un **Command** (cambia stato) o una **Query** (legge). Se è ambiguo, chiedi.
- Scegli un nome che esprima **l'intento** con il linguaggio ubiquo (`ConfirmOrder`, non `UpdateOrder`). Proponilo all'utente se nuovo.
- Elenca le **regole di business** coinvolte: andranno nel Domain, non nell'handler.
- Se servono dati o azioni di un altro componente, **non importarlo**: usa un evento dello Shared Kernel o una query di sola lettura.

## 2. Implementazione, dal centro verso l'esterno

1. **Domain**: aggiungi/modifica metodi dell'aggregato che esprimono l'intento e proteggono le invarianti; registra un evento
   di dominio se altri devono reagire. Scrivi i **test di dominio**.
2. **Application**: in `Application/Command/<Nome>/` oppure `Application/Query/<Nome>/` crea Command/Query, Handler e Result.
   - Command handler: carica → chiama il dominio → salva → restituisce un Result minimo.
   - Query handler: delega alla port `I<Aggregato>Query`; mai entità nel risultato.
3. **Port**: se manca un metodo nella port di persistenza/lettura, aggiungilo modellandolo sul bisogno del caso d'uso.
4. **Infrastructure**: implementa il nuovo metodo in tutti gli adapter della port.
5. **User Interface**: esponi il caso d'uso solo se richiesto, con un adapter che costruisce il messaggio e lo invia al bus.
{{UseCaseStackSteps}}

## 3. Chiusura

Esegui `/verifica-architettura`. Riassumi all'utente: file creati, dove e perché, regole di business introdotte.
