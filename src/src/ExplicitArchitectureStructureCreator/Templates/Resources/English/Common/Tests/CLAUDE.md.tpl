# Tests — rules

## Test types

| Type | What it verifies | Allowed dependencies |
|------|------------------|----------------------|
| **Domain** | Entity, value object and domain service rules and invariants | None (Core only) |
| **Use case** | Correct handler orchestration | **Port** fakes/mocks |
| **Architectural** | Dependency rules between layers and components | Analysis tool |
| Integration (optional) | An adapter works with the real tool | The real tool (database, SMTP, ...) |

## Rules

- Core tests do **not** use databases, networks, file systems or real clocks: use port fakes.
- Test structure **mirrors** the code: `Component/<Nome>Component/...`.
- One test = one behavior. Use names describing behavior and expectation (see conventions below).
- Arrange / Act / Assert pattern, with a blank line separating the three blocks.
- Every bug fix comes with a test reproducing it.
- **Never disable or modify architectural tests** to make a violation pass: fix the code.
  Changing a rule genuinely requires an ADR and the user's confirmation.

{{StackNotes}}
