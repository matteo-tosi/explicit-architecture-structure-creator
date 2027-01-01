# Automatic architectural checks — {{ProjectName}}

The `CLAUDE.md` rules must be **verified by a tool**, run alongside tests and in CI.
Claude Code: when the user chooses the stack, propose the corresponding configuration below and add its commands to `CLAUDE.md`.

## Minimum rules to configure

| # | Rule |
|---|------|
| 1 | `src/Core` depends on neither `src/Infrastructure` nor `src/UserInterface`. |
| 2 | `src/Core` does not depend on frameworks or vendor libraries (ORM, HTTP, SDK). |
| 3 | `Component/<X>Component/Domain` depends on neither `Application` nor `Core/Port`. |
| 4 | A component does not depend on another component (only on `SharedKernel` and `Port`). |
| 5 | `SharedKernel` depends on neither components nor `Port`. |
| 6 | `Port` does not depend on any component. |

## PHP — Deptrac (`deptrac.yaml`)

```yaml
deptrac:
  paths: [./src]
  layers:
    - { name: UserInterface,  collectors: [{ type: directory, value: src/UserInterface/.* }] }
    - { name: Infrastructure, collectors: [{ type: directory, value: src/Infrastructure/.* }] }
    - { name: Application,    collectors: [{ type: directory, value: src/Core/Component/.*/Application/.* }] }
    - { name: Domain,         collectors: [{ type: directory, value: src/Core/Component/.*/Domain/.* }] }
    - { name: Port,           collectors: [{ type: directory, value: src/Core/Port/.* }] }
    - { name: SharedKernel,   collectors: [{ type: directory, value: src/Core/SharedKernel/.* }] }
  ruleset:
    UserInterface:  [Application, Domain, Port, SharedKernel]
    Infrastructure: [Application, Domain, Port, SharedKernel]
    Application:    [Domain, Port, SharedKernel]
    Domain:         [SharedKernel]
    Port:           [SharedKernel]
    SharedKernel:   []
```

Component isolation (rule 4) requires one layer per component
(`BillingComponent`, `CatalogComponent`, ...) without mutual dependencies in the `ruleset`.
Command: `vendor/bin/deptrac analyse`.

## TypeScript / JavaScript — dependency-cruiser (`.dependency-cruiser.cjs`)

```js
module.exports = {
  forbidden: [
    { name: 'core-not-to-outside', severity: 'error',
      from: { path: '^src/Core' }, to: { path: '^src/(Infrastructure|UserInterface)' } },
    { name: 'domain-not-to-application', severity: 'error',
      from: { path: '^src/Core/Component/[^/]+/Domain' }, to: { path: '(/Application/|^src/Core/Port)' } },
    { name: 'no-cross-component', severity: 'error',
      from: { path: '^src/Core/Component/([^/]+)/' },
      to: { path: '^src/Core/Component/([^/]+)/', pathNot: '^src/Core/Component/$1/' } },
    { name: 'shared-kernel-independent', severity: 'error',
      from: { path: '^src/Core/SharedKernel' }, to: { path: '^src/Core/(Component|Port)' } },
    { name: 'core-no-frameworks', severity: 'error',
      from: { path: '^src/Core' }, to: { dependencyTypes: ['npm'] } }
  ],
  options: { tsConfig: { fileName: 'tsconfig.json' } }
};
```

Command: `npx depcruise src --config .dependency-cruiser.cjs`.
For a frontend (React/Vue/Angular), visual components belong in `src/UserInterface/Website/<App>/` and call Core only through commands/queries.

## Python — import-linter (`.importlinter`)

```ini
[importlinter]
root_package = {{ProjectName}}

[importlinter:contract:layers]
name = {{EnforcementLayersName}}
type = layers
layers =
    {{ProjectName}}.UserInterface | {{ProjectName}}.Infrastructure
    {{ProjectName}}.Core

[importlinter:contract:components]
name = {{EnforcementComponentsName}}
type = independence
modules =
    {{ProjectName}}.Core.Component.*
```

Command: `lint-imports`.

## Java / Kotlin — ArchUnit

Use `layeredArchitecture()` for rules 1–3 and `slices().matching("..Component.(*)..").should().notDependOnEachOther()` for rule 4.

## Other languages

Find a static dependency-analysis tool and express the same six rules. If none exists, write a test
that analyzes source file imports. **Do not leave the rules only on paper.**
