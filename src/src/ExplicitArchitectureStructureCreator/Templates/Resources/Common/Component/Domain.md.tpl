# {{ComponentName}}Component / Domain — regole

Il Domain è il **centro** di {{ComponentName}}: dati e regole di business, indipendenti da chi li attiva e da dove sono salvati.

## Cosa ci va

- **Aggregate root** (`<Aggregato>Aggregate/<Aggregato>`): l'unico punto di accesso per modificare l'aggregato; protegge le invarianti.
- **Entità figlie**: modificate solo passando dalla root.
- **Value object**: immutabili, confrontati per valore, si validano nel costruttore (`Email`, `Money`, `Quantity`).
- **Enum di dominio**.
- **Domain service**: logica che coinvolge più aggregati e non appartiene a nessuno (`PricingPolicy`).
- **Registrazione degli eventi di dominio**: l'aggregato registra cosa è successo (`AddDomainEvent(new OrderConfirmedDomainEvent(...))`).

## Regole

- **Non dipende da nulla** fuori dal dominio: niente Application, niente repository, niente port, niente framework, niente I/O.
- Le proprietà si modificano **solo con metodi che esprimono intento** (`Rename`, `Confirm`, `Cancel`), mai con setter pubblici.
- Ogni metodo che cambia stato termina verificando le invarianti (es. un metodo privato `EnsureValidState()`).
- Errori di business → eccezioni di dominio o result esplicite, con messaggi chiari.
- Niente metodi aggiunti solo per comodità della UI o di un template.
- Niente suffisso `Entity` nei nomi: `Invoice`, non `InvoiceEntity`.
- Tutta la logica qui dentro **deve essere coperta da test unitari** (veloci, senza mock di infrastruttura).

{{StackNotes}}
