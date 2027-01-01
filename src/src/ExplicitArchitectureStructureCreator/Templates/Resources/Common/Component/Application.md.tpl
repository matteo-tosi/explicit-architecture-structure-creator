# {{ComponentName}}Component / Application — regole

L'Application layer contiene i **casi d'uso** di {{ComponentName}} e li **orchestra**. Non contiene regole di business.

## Cosa ci va

| Cartella        | Contenuto                                                                                         |
|-----------------|---------------------------------------------------------------------------------------------------|
| `Command/<X>/`  | `<X>Command` (DTO con l'intento: `RegisterCustomer`, non `UpdateCustomer`), `<X>CommandHandler`, `<X>CommandResult`. |
| `Query/<X>/`    | `<X>Query`, `<X>QueryHandler`, `<X>QueryResult` (+ eventuali DTO di lettura).                     |
| `Query/`        | `I<Aggregato>Query`: port di **lettura**. Restituisce DTO/Result, **mai entità**.                |
| `Repository/`   | `I<Aggregato>Repository`: port di **scrittura**. Carica e salva aggregati interi.                 |
| `Listener/`     | `<Evento>Listener`: reagisce a un evento (di questo o di un altro componente) inviando un command del proprio componente o usando una port per un effetto collaterale (email, notifica). |

## Passi tipici di un Command Handler

1. Carica l'aggregato dal repository (`LoadAsync`), oppure lo crea con il suo costruttore/factory.
2. Chiama **un metodo di dominio** sull'aggregato (`order.Confirm()`), che applica le regole e registra gli eventi.
3. Salva con il repository (`SaveAsync`): il salvataggio pubblica gli eventi di dominio registrati.
4. Restituisce un `Result` minimo (ID creato, esito). **Nessun dato di lettura**: per quello c'è una query.

## Passi tipici di un Query Handler

1. Delega alla port di lettura `I<Aggregato>Query`.
2. Restituisce il risultato così com'è. **Nessuna modifica di stato**, nessuna entità.

## Divieti

- `if` di business nell'handler ("se il cliente è VIP applica lo sconto") → spostali nel Domain.
- Dipendenze verso Infrastructure, UI o altri componenti.
- Handler che chiamano altri handler direttamente: per concatenare casi d'uso usa un evento + listener.
- Application Service "vuoti" che passano la chiamata: l'handler contiene il caso d'uso (ADR 0001).

{{StackNotes}}
