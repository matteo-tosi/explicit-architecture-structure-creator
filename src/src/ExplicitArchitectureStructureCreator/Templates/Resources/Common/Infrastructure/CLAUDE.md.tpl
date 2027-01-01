# Infrastructure — regole

Qui vivono i **driven (secondary) adapter**: il codice che collega il Core ai tool (database, email, file system, API di terzi).
Ogni adapter **implementa una port** del Core e traduce verso la libreria del vendor.

## Struttura

```
Infrastructure/
└── <Tool>/                 ← tipo di tool, allineato alla port: Persistence, EmailSender, Clock, ...
    └── <Vendor>/           ← tecnologia concreta: EfCore, InMemory, Smtp, SendGrid, System, ...
        └── <...>Adapter / <Aggregato>Repository / <Aggregato>Query
```

Separare per vendor permette di avere **più adapter per la stessa port** (es. `InMemory` per lo sviluppo, `EfCore` in produzione).

## Regole

- **Nessuna logica di business.** Solo traduzione: dal modello del Core al modello del tool e viceversa.
- Un adapter dipende dalla port **e** dal tool; il Core dipende solo dalla port.
- I modelli di persistenza (tabelle, documenti) sono **separati** dalle entità di dominio: si mappano nell'adapter.
- Il repository salva **l'aggregato intero** e, dopo il salvataggio, pubblica gli eventi di dominio registrati dall'aggregato.
- Gli adapter di lettura (`<Aggregato>Query`) restituiscono DTO/Result, mai entità, e non modificano dati.
- Configurazioni, connection string e segreti si leggono da configurazione, **mai** hardcoded.
- Nome dell'adapter = ruolo + tecnologia: `SmtpEmailSenderAdapter`, `EfCoreOrderRepository`.
- Nuova port + adapter: usa `/nuova-porta`.

{{StackNotes}}
