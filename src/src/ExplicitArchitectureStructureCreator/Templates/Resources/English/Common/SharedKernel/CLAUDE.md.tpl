# Shared Kernel — rules

The Shared Kernel is the **minimum** shared code that lets components collaborate **without knowing one another**.
Every change here affects **all** components: treat it as a change to a public contract.

## What belongs here (and only this)

```
SharedKernel/
├── Component/<Nome>Component/
│   ├── <Aggregato>Aggregate/<Aggregato>Id   ← typed identifiers that other components must reference
│   └── DomainEvent/<Fatto>DomainEvent        ← events emitted by <Nome> and listened to by others
└── ValueObject/                             ← value objects used by multiple components (Email, Money, ...)
```

## Rules

- **Does not depend on any component**, its Application/Domain, or Infrastructure/UI.
- Events contain **only simple data**: typed identifiers, value objects, primitives. **Never complete entities.**
- Events use the **past tense** and describe **what** happened, not why: `OrderConfirmedDomainEvent`.
- Before adding anything, ask: "is this really needed by more than one component?" If not, keep it in the component.
- Before **modifying or removing** anything: find every usage in every component and warn the user of the impact.
- No business logic here: at most, value object validation.

{{StackNotes}}
