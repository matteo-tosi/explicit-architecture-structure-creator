# Controlli architetturali automatici — {{ProjectName}}

Le regole di `CLAUDE.md` devono essere **verificate da uno strumento**, eseguito insieme ai test e in CI.
Claude Code: quando l'utente sceglie lo stack, proponi la configurazione corrispondente qui sotto e aggiungi i comandi a `CLAUDE.md`.

## Regole minime da configurare

| # | Regola                                                                                  |
|---|-----------------------------------------------------------------------------------------|
| 1 | `src/Core` non dipende da `src/Infrastructure` né da `src/UserInterface`.               |
| 2 | `src/Core` non dipende da framework o librerie di vendor (ORM, HTTP, SDK).              |
| 3 | `Component/<X>Component/Domain` non dipende da `Application` né da `Core/Port`.         |
| 4 | Un componente non dipende da un altro componente (solo da `SharedKernel` e `Port`).     |
| 5 | `SharedKernel` non dipende da nessun componente né da `Port`.                           |
| 6 | `Port` non dipende da nessun componente.                                                |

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

L'isolamento tra componenti (regola 4) si ottiene con un layer per componente
(`BillingComponent`, `CatalogComponent`, ...) senza dipendenze reciproche nel `ruleset`.
Comando: `vendor/bin/deptrac analyse`.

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

Comando: `npx depcruise src --config .dependency-cruiser.cjs`.
Per un frontend (React/Vue/Angular) i componenti visuali stanno in `src/UserInterface/Website/<App>/` e chiamano il Core solo tramite command/query.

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

Comando: `lint-imports`.

## Java / Kotlin — ArchUnit

Usa `layeredArchitecture()` per le regole 1–3 e `slices().matching("..Component.(*)..").should().notDependOnEachOther()` per la regola 4.

## Altri linguaggi

Cerca uno strumento di analisi delle dipendenze statico ed esprimi le stesse 6 regole. Se non esiste, scrivi un test che
analizza gli import dei file sorgente. **Non lasciare le regole solo sulla carta.**
