# {{ComponentName}}Component / Application — rules

The Application layer contains the **use cases** of {{ComponentName}} and **orchestrates** them. It contains no business rules.

## What belongs here

| Folder | Contents |
|--------|----------|
| `Command/<X>/` | `<X>Command` (DTO expressing intent: `RegisterCustomer`, not `UpdateCustomer`), `<X>CommandHandler`, `<X>CommandResult`. |
| `Query/<X>/` | `<X>Query`, `<X>QueryHandler`, `<X>QueryResult` (+ any read DTOs). |
| `Query/` | `I<Aggregato>Query`: **read** port. Returns DTOs/Results, **never entities**. |
| `Repository/` | `I<Aggregato>Repository`: **write** port. Loads and saves whole aggregates. |
| `Listener/` | `<Evento>Listener`: reacts to an event (from this or another component) by sending a command of its own component or using a port for a side effect (email, notification). |

## Typical Command Handler steps

1. Load the aggregate from the repository (`LoadAsync`), or create it using its constructor/factory.
2. Call **a domain method** on the aggregate (`order.Confirm()`), which applies rules and records events.
3. Save through the repository (`SaveAsync`): saving publishes the recorded domain events.
4. Return a minimal `Result` (created identifier, outcome). **No read data**: use a query for that.

## Typical Query Handler steps

1. Delegate to the `I<Aggregato>Query` read port.
2. Return the result unchanged. **No state changes**, no entities.

## Prohibitions

- Business `if` statements in the handler ("if the customer is VIP, apply the discount") → move them to the Domain.
- Dependencies on Infrastructure, UI or other components.
- Handlers calling other handlers directly: chain use cases through an event + listener.
- Empty Application Services that forward calls: the handler contains the use case (ADR 0001).

{{StackNotes}}
