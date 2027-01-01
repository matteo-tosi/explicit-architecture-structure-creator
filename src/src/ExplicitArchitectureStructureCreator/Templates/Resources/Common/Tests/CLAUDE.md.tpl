# Test — regole

## Tipi di test

| Tipo                    | Cosa verifica                                                      | Dipendenze ammesse              |
|-------------------------|--------------------------------------------------------------------|---------------------------------|
| **Dominio**             | Regole e invarianti di entità, value object, domain service        | Nessuna (solo il Core)          |
| **Caso d'uso**          | Che un handler orchestri correttamente                             | Fake/mock delle **port**        |
| **Architetturali**      | Le regole di dipendenza tra layer e componenti                     | Strumento di analisi            |
| Integrazione (opzionale)| Che un adapter funzioni con il tool reale                          | Il tool reale (DB, SMTP, ...)   |

## Regole

- I test del Core **non** usano database, rete, file system o orologio reale: si usano fake delle port.
- La struttura dei test **rispecchia** quella del codice: `Component/<Nome>Component/...`.
- Un test = un comportamento. Nome che descrive comportamento e attesa (vedi convenzioni sotto).
- Pattern Arrange / Act / Assert, con i tre blocchi separati da una riga vuota.
- Ogni bug corretto nasce con un test che lo riproduce.
- I **test architetturali non si disattivano e non si modificano** per far passare una violazione: si corregge il codice.
  Se una regola va cambiata davvero serve un ADR e la conferma dell'utente.

{{StackNotes}}
