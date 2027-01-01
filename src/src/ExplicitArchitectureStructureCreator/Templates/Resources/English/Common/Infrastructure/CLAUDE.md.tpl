# Infrastructure — rules

The **driven (secondary) adapters** live here: code connecting the Core to tools (databases, email, file systems, third-party APIs).
Every adapter **implements a Core port** and translates to the vendor library.

## Structure

```
Infrastructure/
└── <Tool>/                 ← tool type, aligned with the port: Persistence, EmailSender, Clock, ...
    └── <Vendor>/           ← concrete technology: EfCore, InMemory, Smtp, SendGrid, System, ...
        └── <...>Adapter / <Aggregato>Repository / <Aggregato>Query
```

Separating by vendor allows **multiple adapters for the same port** (e.g. `InMemory` for development, `EfCore` in production).

## Rules

- **No business logic.** Translation only: from the Core model to the tool model and vice versa.
- An adapter depends on the port **and** the tool; the Core depends only on the port.
- Persistence models (tables, documents) are **separate** from domain entities: map them in the adapter.
- The repository saves **the whole aggregate** and, after saving, publishes the domain events recorded by the aggregate.
- Read adapters (`<Aggregato>Query`) return DTOs/Results, never entities, and do not modify data.
- Read settings, connection strings and secrets from configuration; **never** hardcode them.
- Adapter name = role + technology: `SmtpEmailSenderAdapter`, `EfCoreOrderRepository`.
- New port + adapter: use `/nuova-porta`.

{{StackNotes}}
