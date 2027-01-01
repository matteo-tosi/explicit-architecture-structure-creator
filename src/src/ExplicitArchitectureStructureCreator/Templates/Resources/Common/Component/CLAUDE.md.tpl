# Componenti (bounded context) — regole

Ogni sottocartella `<Nome>Component` è un **modulo di dominio** isolato (package by component, "screaming architecture":
la struttura deve dire cosa fa l'applicazione). Adapter e librerie generiche **non** sono componenti.

## Regola di ferro

> Un componente **non ha alcun riferimento** a codice di un altro componente: né classi, né interfacce, né enum, né DTO.

Se due componenti devono collaborare:

| Esigenza                                   | Soluzione                                                                                |
|--------------------------------------------|------------------------------------------------------------------------------------------|
| A deve far succedere qualcosa in B         | A emette un **evento** (classe nello `SharedKernel`); B ha un **Listener** che lo ascolta. |
| A deve conoscere l'identità di un dato di B| Usa l'**ID tipizzato** di B che sta nello `SharedKernel` (mai l'entità).                 |
| A deve leggere dati di B                   | Una **query in sola lettura** (port di lettura di A) o una copia locale aggiornata dagli eventi di B. |
| A deve modificare dati di B                | **Vietato.** Emetti un evento e lascia che B modifichi i propri dati.                     |

## Anatomia di un componente

```
<Nome>Component/
├── CLAUDE.md                       ← scheda del componente: scopo, linguaggio, eventi emessi/ascoltati
├── Application/
│   ├── Command/<CasoDUso>/          ← <CasoDUso>Command + Handler + Result
│   ├── Query/<CasoDUso>/            ← <CasoDUso>Query + Handler + Result (+ DTO)
│   ├── Query/I<Aggregato>Query      ← port di LETTURA (implementata in Infrastructure)
│   ├── Listener/                    ← <Evento>Listener: reazioni a eventi (anche di altri componenti)
│   └── Repository/                  ← I<Aggregato>Repository: port di SCRITTURA (implementata in Infrastructure)
└── Domain/
    └── <Aggregato>Aggregate/        ← aggregate root, entità figlie, value object, enum, domain service
```

- Parti semplice: **non creare cartelle con una sola classe** se non sono previste dallo schema sopra.
- Un nuovo componente si crea con il comando `/nuovo-componente`, che aggiorna anche Shared Kernel, test e documentazione.
- Il nome del componente è un termine del dominio al singolare (`Billing`, `Catalog`), con suffisso `Component` nella cartella.
