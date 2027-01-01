# {{ComponentName}}Component / Domain — rules

The Domain is the **center** of {{ComponentName}}: data and business rules, independent of who activates them and where they are stored.

## What belongs here

- **Aggregate root** (`<Aggregato>Aggregate/<Aggregato>`): the only entry point for modifying the aggregate; protects invariants.
- **Child entities**: modified only through the root.
- **Value objects**: immutable, compared by value, validated in the constructor (`Email`, `Money`, `Quantity`).
- **Domain enumerations**.
- **Domain services**: logic involving multiple aggregates that belongs to none of them (`PricingPolicy`).
- **Recording domain events**: the aggregate records what happened (`AddDomainEvent(new OrderConfirmedDomainEvent(...))`).

## Rules

- **Depends on nothing** outside the domain: no Application, repositories, ports, frameworks or I/O.
- Properties are modified **only by methods expressing intent** (`Rename`, `Confirm`, `Cancel`), never by public setters.
- Every state-changing method ends by checking invariants (e.g. a private `EnsureValidState()` method).
- Business errors → domain exceptions or explicit results, with clear messages.
- No methods added solely for the convenience of the UI or a template.
- No `Entity` suffix in names: `Invoice`, not `InvoiceEntity`.
- All logic here **must be covered by unit tests** (fast, without infrastructure mocks).

{{StackNotes}}
