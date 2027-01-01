# Formatting standard — Blazor frontend

The {{ProjectName}} frontend is written in **Blazor**. C# backend rules apply (`docs/standard/`, `.editorconfig`),
together with the following rules for `.razor` files.

## Tool and verification

```bash
dotnet format --verify-no-changes
```

## Key rules

- One component per `.razor` file, a `PascalCase` **noun** name (`HiveList.razor`); routable pages belong in `Pages/`.
- Non-trivial logic in a code-behind `Nome.razor.cs` file (`partial` class), instead of a long `@code` block.
- Public `[Parameter]` parameters in `PascalCase`; `EventCallback` events prefixed with `On` (`OnSaved`).
- No business logic in components: components are **driving adapters** and speak only to Core services/ports.
- HTTP calls to the backend in a dedicated client (driven adapter), never directly in a component.
- Styles in isolated `.razor.css` files; no inline styles except dynamic values.
- End-user text in resource files, not written in markup.

## Checks for Claude Code

1. Run `dotnet format --verify-no-changes` before delivery.
2. Comments in {{CommentsLanguage}}, modifiable names in {{CodeLanguage}}, including `.razor` files; documentation prose in {{AiDocumentationLanguage}} (see `LINGUA_CODICE_E_DOCUMENTAZIONE.md`).
