# User Interface — rules

The **driving (primary) adapters** live here: everything that **starts** a Core use case
(REST APIs, CLI commands, websites, webhooks, scheduled jobs).

## Structure

Separate first by **delivery mechanism**, then by individual UI if needed:

```
UserInterface/
├── Api/<NomeApi>/        ← REST, GraphQL, webhooks
├── Cli/                  ← terminal commands
└── Website/<NomeSito>/   ← user sites, administration sites, ...
```

## Rules

- A driving adapter does **only** the following:
  1. reads and validates the input **format** (required fields, types) — not business rules;
  2. constructs a **Command** or a **Query**;
  3. sends it to the bus;
  4. converts the Result into the channel's response (JSON, text, view model).
- **No business logic**, no direct access to repositories, databases or Infrastructure adapters.
- Channel DTOs (HTTP requests/responses) are separate from commands/queries and entities.
- Multiple UIs may expose the same use case: **do not duplicate** logic; create another adapter that sends the same command.
- The **composition root** (dependency registration, adapter selection) belongs here, at the application's entry point: it is the only place that knows both Core and Infrastructure.

{{StackNotes}}
