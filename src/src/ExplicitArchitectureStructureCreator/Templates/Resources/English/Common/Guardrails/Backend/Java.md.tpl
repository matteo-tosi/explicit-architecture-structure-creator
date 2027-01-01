# Formatting standard — Java backend

The {{ProjectName}} backend is written in **Java**. The mandatory standard is the **Google Java Style Guide**,
verified by **Checkstyle** through `checkstyle.xml` at the root and applied by **Spotless** (google-java-format).

## Tool and verification

```bash
{{FormatCommand}}
```

To apply corrections: `mvn spotless:apply` (Maven) or `gradle spotlessApply` (Gradle).
Declare the plugin in the project's `pom.xml` / `build.gradle`: adding it changes dependencies, so ask the user for confirmation.

## Key rules

- 2-space indentation, lines at most 100 characters, braces on the same line (K&R).
- `PascalCase` for classes and interfaces, `camelCase` for methods and variables, `UPPER_SNAKE_CASE` for `static final` constants.
- Lowercase packages, without underscores, = folder path; one public type per file.
- Explicit imports, no `import x.*`; ASCII order.
- Always include `@Override`; `final` for fields that do not change.
- Javadoc in {{CommentsLanguage}} on non-obvious public classes and methods.

## Checks for Claude Code

1. Do not disable rules in `checkstyle.xml` to pass a check.
2. Run verification before delivery and fix every difference.
