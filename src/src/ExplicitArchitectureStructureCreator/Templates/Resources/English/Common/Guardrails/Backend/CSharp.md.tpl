# Formatting standard — C# backend

The {{ProjectName}} backend is written in **C#**. Style is defined by `.editorconfig` (at the root) and `Directory.Build.props`.

## Tool and verification

```bash
{{FormatCommand}}
```

To apply corrections: the same command without `--verify-no-changes`.

## Key rules

- 4-space indentation, braces on their own line (Allman), one type per file, namespace = folder path.
- `PascalCase` for types, methods, properties; `camelCase` for parameters and local variables; private fields `_camelCase`; constants `UPPER_SNAKE_CASE`.
- Technical interface prefix `I`; `CancellationToken` as the last asynchronous-method parameter. Modifiable names use whole words without abbreviations: preserve an abbreviated suffix such as `Async` only when required by an external API/interface/override contract, not as a general exception.
- `this.` for instance members, as configured in `.editorconfig`.
- Nullable reference types enabled: no unjustified `!` to silence the compiler.
- Classes `sealed` by default; `public` only when needed outside the project.
- XML doc comments (`///`) in {{CommentsLanguage}} on non-obvious public types and members.

## Checks for Claude Code

1. Do not modify `.editorconfig` to pass a style check.
2. Run verification before delivery and fix every difference.
3. Follow surrounding files' style when `.editorconfig` does not cover the case.
