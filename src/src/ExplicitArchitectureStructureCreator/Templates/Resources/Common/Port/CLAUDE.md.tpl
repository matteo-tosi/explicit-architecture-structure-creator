# Port — regole

Una **port** è un'interfaccia del Core che dice **di cosa ha bisogno il Core** da un tool esterno
(inviare email, conoscere l'ora corrente, salvare file, chiamare un servizio di pagamento...).
L'implementazione (**adapter**) sta in `Infrastructure/<Tool>/<Vendor>/`.

## Struttura

```
Port/
└── <Tool>/                 ← un namespace per tipo di tool: EmailSender, Clock, FileStorage, Payment
    ├── I<Tool>             ← l'interfaccia
    └── (DTO / value object della port, se servono)
```

## Regole

- **La port si modella sui bisogni del Core, mai sull'API della libreria.** Se la firma ricalca la libreria (es. `SendGridMessage`), è sbagliata.
- Tipi in ingresso/uscita: solo tipi del linguaggio, del Core o DTO definiti qui. **Mai tipi del vendor.**
- Nomi orientati all'intento: `{{SampleNotifierPortName}}`, `{{SampleClockPortName}}`, non wrapper nominati dal vendor. Parole intere nei nomi modificabili; conserva solo nomi API/contratti tecnici invarianti.
- Qui vanno le port usate da **più componenti** o tecniche (email, clock). Le port di persistenza di un singolo aggregato
  (`I<Aggregato>Repository`, `I<Aggregato>Query`) stanno invece in `Component/<X>Component/Application/` (ADR 0001).
- Nessuna implementazione qui dentro: solo contratti.
- Ogni nuova port nasce con almeno un adapter e un fake/mock per i test. Usa il comando `/nuova-porta`.

{{StackNotes}}
