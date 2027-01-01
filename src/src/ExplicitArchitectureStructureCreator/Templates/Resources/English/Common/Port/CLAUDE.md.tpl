# Port — rules

A **port** is a Core interface that describes **what the Core needs** from an external tool
(sending emails, knowing the current time, saving files, calling a payment service...).
The implementation (**adapter**) belongs in `Infrastructure/<Tool>/<Vendor>/`.

## Structure

```
Port/
└── <Tool>/                 ← one namespace per tool type: EmailSender, Clock, FileStorage, Payment
    ├── I<Tool>             ← the interface
    └── (port DTOs / value objects, if needed)
```

## Rules

- **Model the port on the Core's needs, never on the library's API.** If its signature mirrors the library (e.g. `SendGridMessage`), it is wrong.
- Input/output types: only language types, Core types or DTOs defined here. **Never vendor types.**
- Intent-oriented names: `{{SampleNotifierPortName}}`, `{{SampleClockPortName}}`, not wrappers named after vendors. Use whole words; keep only API/technical-contract names that are invariant.
- Ports used by **multiple components** or technical ports (email, clock) belong here. Persistence ports for a single aggregate
  (`I<Aggregato>Repository`, `I<Aggregato>Query`) instead belong in `Component/<X>Component/Application/` (ADR 0001).
- No implementations here: contracts only.
- Every new port comes with at least one adapter and a fake/mock for tests. Use `/nuova-porta`.

{{StackNotes}}
