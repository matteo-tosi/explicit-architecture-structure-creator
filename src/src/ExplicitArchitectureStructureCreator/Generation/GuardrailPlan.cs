using ExplicitArchitectureStructureCreator.Model;

namespace ExplicitArchitectureStructureCreator.Generation
{
    /// <summary>
    /// Everything about the writing guardrails shared by every profile: segmented project documentation in docs/,
    /// language policy, code style of the chosen backend and frontend, and the frontend folder.
    /// </summary>
    internal static class GuardrailPlan
    {
        private const string GIT_KEEP = ".gitkeep";

        private sealed record DocsCategory(string Folder, string Title, string Purpose, string Contents, string UpdateWhen);

        private static readonly DocsCategory[] _italianCategories =
        {
            new("business-logic", "Logica di business",
                "Descrive cosa fa il sistema in termini di business, componente per componente.",
                "- Un file per componente (`<Nome>Component.md`): scopo, regole di dominio, casi d'uso, eventi.\n- Regole trasversali che coinvolgono più componenti, descritte tramite gli eventi dello Shared Kernel.",
                "Quando cambia una regola di dominio, un aggregato, un caso d'uso, un evento o un listener."),
            new("infrastructure", "Infrastruttura",
                "Descrive come il sistema si collega al mondo esterno: adapter, persistenza, servizi di terzi, configurazione.",
                "- Adapter e port che implementano (database, email, storage, orologio, ...).\n- Variabili d'ambiente, file di configurazione, segreti richiesti (mai i valori).\n- Integrazioni con servizi esterni e loro limiti.",
                "Quando aggiungi o cambi un adapter, la persistenza, una configurazione o un'integrazione."),
            new("api-e-interfacce", "API e interfacce",
                "Descrive i contratti con cui il mondo esterno usa il sistema.",
                "- Endpoint, verbi CLI, DTO di richiesta e risposta.\n- Codici d'errore e loro significato.\n- Regole di versionamento e compatibilità.",
                "Quando aggiungi o cambi un endpoint, un comando CLI, un DTO o un codice d'errore."),
            new("testing", "Test",
                "Descrive come si verifica il sistema.",
                "- Strategia di test (dominio, casi d'uso, architettura, integrazione).\n- Fixture, fake e dati di prova.\n- Comandi per eseguire i test e leggere i risultati.",
                "Quando cambia la strategia di test, un fake condiviso o il modo di eseguire i test."),
            new("operations", "Operazioni",
                "Descrive come si costruisce, si rilascia e si gestisce il sistema.",
                "- Build e pipeline di integrazione continua.\n- Ambienti e relative differenze.\n- Procedura di rilascio e runbook per gli incidenti.",
                "Quando cambiano build, pipeline, ambienti o procedure di rilascio.")
        };

        private static readonly DocsCategory[] _englishCategories =
        {
            new("business-logic", "Business logic",
                "Describes what the system does in business terms, component by component.",
                "- One file per component (`<Name>Component.md`): purpose, domain rules, use cases, events.\n- Cross-component rules, described through Shared Kernel events.",
                "When a domain rule, aggregate, use case, event or listener changes."),
            new("infrastructure", "Infrastructure",
                "Describes how the system connects to the outside world: adapters, persistence, third-party services, configuration.",
                "- Adapters and the ports they implement (database, email, storage, clock, ...).\n- Environment variables, configuration files, required secrets (never their values).\n- External service integrations and their limits.",
                "When you add or change an adapter, persistence, configuration or integration."),
            new("api-e-interfacce", "API and interfaces",
                "Describes the contracts through which the outside world uses the system.",
                "- Endpoints, command-line verbs, request and response data transfer objects.\n- Error codes and their meanings.\n- Versioning and compatibility rules.",
                "When you add or change an endpoint, command-line command, data transfer object or error code."),
            new("testing", "Testing",
                "Describes how the system is verified.",
                "- Test strategy (domain, use cases, architecture, integration).\n- Fixtures, fakes and test data.\n- Commands to run tests and read their results.",
                "When the test strategy, a shared fake or the way tests are run changes."),
            new("operations", "Operations",
                "Describes how the system is built, released and operated.",
                "- Build and continuous integration pipelines.\n- Environments and their differences.\n- Release procedure and incident runbooks.",
                "When builds, pipelines, environments or release procedures change.")
        };

        private static bool UsesEnglishDocumentation(GenerationOptions options)
            => options.AiDocumentationLanguage == NaturalLanguage.English;

        private static string LanguageName(NaturalLanguage language, bool englishDocumentation)
            => (language, englishDocumentation) switch
            {
                (NaturalLanguage.Italian, false) => "italiano",
                (NaturalLanguage.English, false) => "inglese",
                (NaturalLanguage.Italian, true) => "Italian",
                (NaturalLanguage.English, true) => "English",
                _ => throw new ArgumentOutOfRangeException(nameof(language), language, "Unsupported natural language.")
            };

        /// <summary>
        /// Placeholders used by the guardrail templates and by CLAUDE.md ({{Guardrails}}).
        /// </summary>
        public static IReadOnlyDictionary<string, string> BuildValues(GenerationOptions options, string? dotNetSolutionPath)
        {
            var englishDocumentation = UsesEnglishDocumentation(options);
            var backendName = BackendName(options.Backend);
            var formatCommand = options.Backend switch
            {
                BackendLanguage.CSharp => $"dotnet format {dotNetSolutionPath ?? (englishDocumentation ? "<solution>.sln" : "<soluzione>.sln")} --verify-no-changes",
                BackendLanguage.Php => "vendor/bin/php-cs-fixer fix --dry-run --diff",
                BackendLanguage.Python => "ruff format --check . && ruff check .",
                BackendLanguage.Java => "mvn spotless:check checkstyle:check",
                _ => throw new ArgumentOutOfRangeException(nameof(options), options.Backend, "Unsupported backend.")
            };

            var hasFrontend = options.Frontend != FrontendKind.None;
            var frontendFormatCommand = options.Frontend switch
            {
                FrontendKind.Blazor => "dotnet format --verify-no-changes",
                FrontendKind.None => string.Empty,
                _ => "npx prettier --check . && npx eslint ."
            };

            return new Dictionary<string, string>
            {
                ["BackendName"] = backendName,
                ["FrontendName"] = hasFrontend ? options.Frontend.ToString() : englishDocumentation ? "none" : "nessuno",
                ["FrontendNameUpper"] = options.Frontend.ToString().ToUpperInvariant(),
                ["FormatCommand"] = formatCommand,
                ["FrontendFormatCommand"] = frontendFormatCommand,
                ["FrontendSuffix"] = hasFrontend ? $", {options.Frontend}" : string.Empty,
                ["FrontendDocsRow"] = hasFrontend
                    ? englishDocumentation ? "| `frontend/` | Frontend pages, components, routing and state |\n" : "| `frontend/` | Pagine, componenti, routing e stato del frontend |\n"
                    : string.Empty,
                ["Guardrails"] = BuildGuardrailsSection(options, backendName, hasFrontend ? options.Frontend.ToString() : null, formatCommand, frontendFormatCommand)
            };
        }

        /// <summary>
        /// Plans docs/ (index, categories, one business document per component), docs/standard, the formatter
        /// configuration files and the frontend folder.
        /// </summary>
        /// <param name="documentedComponents">Components that get a docs/business-logic/&lt;X&gt;Component.md.</param>
        /// <param name="frontendFolder">Relative folder of the frontend, e.g. "src/UserInterface/Website".</param>
        public static void Plan(
            PlanBuilder plan,
            GenerationOptions options,
            IEnumerable<string> documentedComponents,
            string frontendFolder)
        {
            _ = plan.File("docs/README.md", "Common/docs/Category/DocsIndex.md");

            foreach (var category in UsesEnglishDocumentation(options) ? _englishCategories : _italianCategories)
            {
                _ = plan.File($"docs/{category.Folder}/README.md", "Common/docs/Category/README.md", extraValues: new Dictionary<string, string>
                {
                    ["CategoryTitle"] = category.Title,
                    ["CategoryPurpose"] = category.Purpose,
                    ["CategoryContents"] = category.Contents,
                    ["CategoryUpdateWhen"] = category.UpdateWhen
                });
            }

            foreach (var component in documentedComponents)
            {
                _ = plan.File(
                    $"docs/business-logic/{component}Component.md",
                    "Common/docs/Category/BusinessLogicComponent.md",
                    extraValues: new Dictionary<string, string> { ["ComponentName"] = component });
            }

            _ = plan
                .File("docs/standard/LINGUA_CODICE_E_DOCUMENTAZIONE.md", "Common/Guardrails/LINGUA_CODICE_E_DOCUMENTAZIONE.md")
                .File("docs/standard/DOCUMENTAZIONE_OBBLIGATORIA.md", "Common/Guardrails/DOCUMENTAZIONE_OBBLIGATORIA.md")
                .File($"docs/standard/CODICE_BACKEND_{BackendName(options.Backend).ToUpperInvariant()}.md", $"Common/Guardrails/Backend/{BackendTemplate(options.Backend)}.md");

            PlanBackendConfiguration(plan, options.Backend);

            if (options.Frontend != FrontendKind.None)
            {
                PlanFrontend(plan, options, frontendFolder);
            }
        }

        private static void PlanBackendConfiguration(PlanBuilder plan, BackendLanguage backend)
        {
            switch (backend)
            {
                case BackendLanguage.Php:
                    _ = plan.File(".php-cs-fixer.dist.php", "Common/Guardrails/Config/php-cs-fixer.dist.php");
                    break;

                case BackendLanguage.Python:
                    _ = plan.File("pyproject.toml", "Common/Guardrails/Config/pyproject.toml");
                    break;

                case BackendLanguage.Java:
                    _ = plan.File("checkstyle.xml", "Common/Guardrails/Config/checkstyle.xml");
                    break;
            }
        }

        private static void PlanFrontend(PlanBuilder plan, GenerationOptions options, string frontendFolder)
        {
            var frontend = options.Frontend;
            var englishDocumentation = UsesEnglishDocumentation(options);
            _ = plan
                .File("docs/frontend/README.md", "Common/docs/Category/README.md", extraValues: new Dictionary<string, string>
                {
                    ["CategoryTitle"] = "Frontend",
                    ["CategoryPurpose"] = englishDocumentation
                        ? "Describes the web user interface: how it is organized and how it communicates with the backend."
                        : "Descrive l'interfaccia utente web: come è organizzata e come parla con il backend.",
                    ["CategoryContents"] = englishDocumentation
                        ? "- Main pages and components, routing.\n- State management and backend calls.\n- Conventions specific to the chosen framework."
                        : "- Pagine e componenti principali, routing.\n- Gestione dello stato e delle chiamate al backend.\n- Convenzioni specifiche del framework scelto.",
                    ["CategoryUpdateWhen"] = englishDocumentation
                        ? "When you add or change a page, shared component, routing or state management."
                        : "Quando aggiungi o cambi una pagina, un componente condiviso, il routing o la gestione dello stato."
                })
                .File($"docs/standard/CODICE_FRONTEND_{frontend.ToString().ToUpperInvariant()}.md", $"Common/Guardrails/Frontend/{frontend}.md")
                .File($"{frontendFolder}/CLAUDE.md", "Common/UserInterface/FrontendCLAUDE.md")
                .Content($"{frontendFolder}/{GIT_KEEP}", string.Empty);

            if (frontend != FrontendKind.Blazor)
            {
                _ = plan
                    .File(".prettierrc", "Common/Guardrails/Config/prettierrc")
                    .File(".eslintrc.json", $"Common/Guardrails/Config/eslintrc.{frontend.ToString().ToLowerInvariant()}.json");
            }
        }

        private static string BuildGuardrailsSection(GenerationOptions options, string backendName, string? frontendName, string formatCommand, string frontendFormatCommand)
        {
            var englishDocumentation = UsesEnglishDocumentation(options);
            var codeLanguage = LanguageName(options.CodeLanguage, englishDocumentation);
            var commentsLanguage = LanguageName(options.CommentsLanguage, englishDocumentation);
            var documentationLanguage = LanguageName(options.AiDocumentationLanguage, englishDocumentation);
            var configurationName = options.CodeLanguage == NaturalLanguage.Italian ? "configurazione" : "configuration";
            var messageName = options.CodeLanguage == NaturalLanguage.Italian ? "messaggio" : "message";
            var frontend = frontendName == null
                ? string.Empty
                : $" Frontend **{frontendName}**: `docs/standard/CODICE_FRONTEND_{frontendName.ToUpperInvariant()}.md`, {(englishDocumentation ? "verify with" : "verifica con")} `{frontendFormatCommand}`.";

            if (englishDocumentation)
            {
                return $"""
                    ## Writing guardrails (non-negotiable)

                    11. **Independent language preferences.** Project-defined identifiers and log/error messages use **{codeLanguage}**; comments use **{commentsLanguage}**;
                        documentation (`docs/`, every `CLAUDE.md`, architecture decision records, README) uses **{documentationLanguage}**. Commit messages and branch names remain **English** as a separate technical convention.
                        These preferences do not prescribe the language of conversation with the user. Details and compatibility exceptions: `docs/standard/LINGUA_CODICE_E_DOCUMENTAZIONE.md`.
                    12. **Keep documentation current.** Every change updates its related documents in `docs/` in the same work
                        (`business-logic/`, `infrastructure/`, `api-e-interfacce/`, `testing/`, `operations/`, `adr/`). Full map:
                        `docs/standard/DOCUMENTAZIONE_OBBLIGATORIA.md`. Guided command: `/aggiorna-documentazione`.
                    13. **Code formatting.** Backend **{backendName}**: `docs/standard/CODICE_BACKEND_{backendName.ToUpperInvariant()}.md`, verify with `{formatCommand}`.{frontend}
                        Run verification before delivery and do not disable rules to make it pass.
                    14. **Whole words, no abbreviations.** Every project-defined, changeable identifier uses complete, meaningful words in the chosen code language,
                        including parameters, temporary variables, constants, file names and changeable folder/namespace segments: `repository`, not `repo`; `{configurationName}`, not `config`; `{messageName}`, not `msg`.
                        Keep only names required by keywords, external APIs/frameworks or declared invariant technical contracts for compatibility; there is no blanket exception for acronyms.
                        See `docs/architettura/CONVENZIONI_NAMING.md`.
                    """;
            }

            return $"""
                ## Guardrail di scrittura (non negoziabili)

                11. **Preferenze linguistiche indipendenti.** Identificatori definiti dal progetto e messaggi di log/errore sono in **{codeLanguage}**; i commenti sono in **{commentsLanguage}**;
                    la documentazione (`docs/`, ogni `CLAUDE.md`, ADR, README) è in **{documentationLanguage}**. Messaggi di commit e nomi dei branch restano in **inglese** come convenzione tecnica separata.
                    Queste preferenze non impongono la lingua della conversazione con l'utente. Dettagli ed eccezioni di compatibilità: `docs/standard/LINGUA_CODICE_E_DOCUMENTAZIONE.md`.
                12. **Documentazione sempre aggiornata.** Ogni modifica aggiorna nello stesso lavoro i documenti collegati in `docs/`
                    (`business-logic/`, `infrastructure/`, `api-e-interfacce/`, `testing/`, `operations/`, `adr/`). Mappa completa:
                    `docs/standard/DOCUMENTAZIONE_OBBLIGATORIA.md`. Comando guidato: `/aggiorna-documentazione`.
                13. **Formattazione del codice.** Backend **{backendName}**: `docs/standard/CODICE_BACKEND_{backendName.ToUpperInvariant()}.md`, verifica con `{formatCommand}`.{frontend}
                    Esegui la verifica prima di consegnare e non disattivare regole per farla passare.
                14. **Parole intere, niente abbreviazioni.** Ogni identificatore modificabile definito dal progetto usa parole complete e significative nella lingua del codice scelta,
                    inclusi parametri, variabili temporanee, costanti, nomi di file e segmenti modificabili di cartella/namespace: `repository`, non `repo`; `{configurationName}`, non `config`; `{messageName}`, non `msg`.
                    Conserva solo i nomi imposti da keyword, API/framework esterni o contratti tecnici dichiarati invarianti per compatibilità; nessuna esenzione generica per gli acronimi.
                    Vedi `docs/architettura/CONVENZIONI_NAMING.md`.
                """;
        }

        private static string BackendName(BackendLanguage backend)
            => backend switch
            {
                BackendLanguage.CSharp => "CSharp",
                BackendLanguage.Php => "Php",
                BackendLanguage.Python => "Python",
                BackendLanguage.Java => "Java",
                _ => throw new ArgumentOutOfRangeException(nameof(backend), backend, "Unsupported backend.")
            };

        private static string BackendTemplate(BackendLanguage backend) => BackendName(backend);
    }
}
