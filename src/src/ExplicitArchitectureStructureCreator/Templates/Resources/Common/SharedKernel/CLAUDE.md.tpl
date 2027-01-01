# Shared Kernel — regole

Lo Shared Kernel è il **minimo** codice condiviso che permette ai componenti di collaborare **senza conoscersi**.
Ogni modifica qui impatta **tutti** i componenti: trattala come una modifica a un contratto pubblico.

## Cosa ci va (e solo questo)

```
SharedKernel/
├── Component/<Nome>Component/
│   ├── <Aggregato>Aggregate/<Aggregato>Id   ← ID tipizzati che altri componenti devono poter referenziare
│   └── DomainEvent/<Fatto>DomainEvent        ← eventi emessi da <Nome> e ascoltati da altri
└── ValueObject/                             ← value object usati da più componenti (Email, Money, ...)
```

## Regole

- **Non dipende da nessun componente**, né da Application/Domain di alcuno, né da Infrastructure/UI.
- Gli eventi contengono **solo dati semplici**: ID tipizzati, value object, tipi primitivi. **Mai entità complete.**
- Gli eventi sono al **passato** e descrivono **cosa** è successo, non perché: `OrderConfirmedDomainEvent`.
- Prima di aggiungere qualcosa chiediti: "serve davvero a più di un componente?". Se no, resta nel componente.
- Prima di **modificare o rimuovere** qualcosa: cerca tutti gli utilizzi in tutti i componenti e avvisa l'utente dell'impatto.
- Mai logica di business qui: al massimo validazione del value object.

{{StackNotes}}
