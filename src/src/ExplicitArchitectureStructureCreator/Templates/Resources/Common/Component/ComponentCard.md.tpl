# {{ComponentName}}Component — scheda del bounded context

> Compila questa scheda **prima** di scrivere codice nel componente e tienila aggiornata.
> Claude Code: se una sezione è vuota, chiedi all'utente di completarla invece di inventarla.

## Scopo

_Quale problema di business risolve {{ComponentName}}? Di quali dati è l'unico proprietario?_

- (da compilare)

## Linguaggio ubiquo del componente

| Termine | Significato nel contesto di {{ComponentName}} |
|---------|-----------------------------------------------|
| (da compilare) |                                         |

## Aggregati

| Aggregato | Invarianti principali |
|-----------|-----------------------|
| (da compilare) |                  |

## Casi d'uso

| Tipo    | Nome (es. `Register{{ComponentName}}Command`) | Descrizione |
|---------|------------------------------------------------|-------------|
| Command | (da compilare)                                 |             |
| Query   | (da compilare)                                 |             |

## Eventi

| Direzione | Evento (nello Shared Kernel) | Note |
|-----------|------------------------------|------|
| Emette    | (da compilare)               |      |
| Ascolta   | (da compilare)               |      |

## Regole locali

- Il componente {{ComponentName}} non importa nulla dagli altri componenti (vedi `../CLAUDE.md`).
- Gli ID e gli eventi che altri componenti devono conoscere stanno in `SharedKernel/Component/{{ComponentName}}Component/`.
