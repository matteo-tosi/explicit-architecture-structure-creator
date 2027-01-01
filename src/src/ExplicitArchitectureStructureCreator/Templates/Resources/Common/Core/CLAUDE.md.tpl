# Application Core — regole

Il Core **è** l'applicazione: contiene tutta la logica di business di {{ProjectName}}.
Deve poter compilare, girare ed essere testato **senza** database, rete, framework web o UI.

## Contenuto

| Cartella          | Cosa contiene                                                                 |
|-------------------|-------------------------------------------------------------------------------|
| `Component/`      | Un sottocartella per ogni bounded context (`<Nome>Component`). Vedi `Component/CLAUDE.md`. |
| `Port/`           | Interfacce verso tool esterni condivise tra componenti. Vedi `Port/CLAUDE.md`. |
| `SharedKernel/`   | ID, eventi e value object usati da più componenti. Vedi `SharedKernel/CLAUDE.md`. |

## Regole di dipendenza

- Il Core **non** {{ImportVerb}} nulla da `Infrastructure` né da `UserInterface`.
- Il Core **non** usa librerie di vendor (ORM, client HTTP, SDK email, framework web). Se serve un tool → port in `Port/` + adapter in Infrastructure.
- Dentro un componente: `Domain` non dipende da `Application`; `Application` può usare `Domain`.
- Un componente dipende solo da sé stesso, da `SharedKernel`, da `Port` e dalle librerie di base del linguaggio (language extension).
- `SharedKernel` non dipende da nessun componente.

## Strati, dall'esterno al centro

1. **Application** — casi d'uso (command/query + handler), listener di eventi, port di persistenza del componente. Orchestra, **non contiene regole di business**.
2. **Domain Service** — logica che coinvolge più entità e non appartiene a nessuna.
3. **Domain Model** — entità, aggregati, value object, enum, eventi di dominio. Il centro: non dipende da nulla.

Gli strati esterni possono chiamare direttamente qualunque strato interno: **non** creare classi "di passaggio" senza logica.

{{StackNotes}}
