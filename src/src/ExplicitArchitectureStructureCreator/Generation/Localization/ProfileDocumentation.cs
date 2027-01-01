using ExplicitArchitectureStructureCreator.Model;

namespace ExplicitArchitectureStructureCreator.Generation
{
    /// <summary>
    /// Profile prose selected independently from the language of generated identifiers and comments.
    /// Values are final text, not nested template placeholders.
    /// </summary>
    internal static class ProfileDocumentation
    {
        public static Dictionary<string, string> GetAgnosticValues(GenerationOptions options)
        {
            var english = options.AiDocumentationLanguage == NaturalLanguage.English;
            return new Dictionary<string, string>
            {
                ["ComponentName"] = english ? "<Name>" : "<Nome>",
                ["ImportKeyword"] = "`import`/`use`/`require`",
                ["ImportVerb"] = english ? "imports (`import`/`use`)" : "importa (`import`/`use`)",
                ["GlossaryRows"] = BuildGlossaryRows(options, includeSample: false),
                ["BusDecision"] = english
                    ? "If the chosen language has an established bus library (for example Symfony Messenger or a mediator library), use it behind your own interface; otherwise use a minimal in-house dispatcher. Record the choice in an architecture decision record."
                    : "Se il linguaggio scelto ha una libreria di bus consolidata (es. Symfony Messenger, una libreria mediator) usala dietro un'interfaccia propria; altrimenti un dispatcher minimale scritto in casa. Registra la scelta in un ADR.",
                ["EnforcementDecision"] = english
                    ? "The tool for the chosen stack is described in `docs/architettura/ENFORCEMENT.md`: configure it before writing the first use case."
                    : "Lo strumento per lo stack scelto è descritto in `docs/architettura/ENFORCEMENT.md`: va configurato prima di scrivere il primo caso d'uso.",
                ["VerifyScope"] = string.Empty,
                ["Commands"] = english
                    ? "_Complete this when the stack is chosen: build, test, architecture checks (see `docs/architettura/ENFORCEMENT.md`) and start commands._\n\n> Claude Code: if this section is not completed yet, ask the user which commands to use and offer to update it."
                    : "_Da completare quando si sceglie lo stack: comandi di build, test, controlli architetturali (vedi `docs/architettura/ENFORCEMENT.md`) e avvio._\n\n> Claude Code: se questa sezione non è ancora compilata, chiedi all'utente quali comandi usare e proponi di aggiornarla.",
                ["VerifyCommands"] = english
                    ? "Run the test and architecture check commands listed in the \"Commands\" section of `CLAUDE.md`.\nIf the tool is not configured yet, tell the user and propose the configuration described in `docs/architettura/ENFORCEMENT.md`."
                    : "Esegui i comandi di test e di controllo architetturale indicati nella sezione \"Comandi\" di `CLAUDE.md`.\nSe lo strumento non è ancora configurato, segnalalo all'utente e proponi la configurazione descritta in `docs/architettura/ENFORCEMENT.md`.",
                ["NewComponentStackSteps"] = english
                    ? "   - Update the architecture check tool configuration if it lists components explicitly."
                    : "   - Aggiorna la configurazione dello strumento di controllo architetturale se elenca i componenti esplicitamente.",
                ["UseCaseStackSteps"] = english
                    ? "6. Add domain and handler tests in the matching folder under `tests/`."
                    : "6. Aggiungi i test del dominio e dell'handler nella cartella speculare di `tests/`.",
                ["PortStackSteps"] = english
                    ? "   - Register the adapter in the project's composition root (dependency injection container or factory)."
                    : "   - Registra l'adapter nel composition root (container di dependency injection o factory) del progetto.",
                ["EventStackSteps"] = english
                    ? "8. Register the listener with the project's event dispatcher."
                    : "8. Registra il listener presso il dispatcher di eventi del progetto."
            };
        }

        public static Dictionary<string, string> GetValues(
            GenerationOptions options,
            string coreTestsName,
            string architectureTestsName,
            string infrastructureName,
            string coreName)
        {
            var english = options.AiDocumentationLanguage == NaturalLanguage.English;
            var componentPlaceholder = english ? "<Name>" : "<Nome>";
            var sampleName = options.CodeLanguage == NaturalLanguage.Italian ? "Nota" : "Note";
            var eventTypeParameter = options.CodeLanguage == NaturalLanguage.Italian ? "TEvento" : "TEvent";
            var values = new Dictionary<string, string>
            {
                ["ComponentName"] = componentPlaceholder,
                ["ImportKeyword"] = "`using`",
                ["ImportVerb"] = english ? "imports (`using`)" : "importa (`using`)",
                ["BusDecision"] = english
                    ? "In .NET the bus is **MediatR 12.x**, behind `ICqrsEventPublisher` and `IDomainEventPublisher` in `lib/DotNetExtensions`; handlers are registered by convention with `AddCqrsMediator` (Scrutor). MediatR stays on 12.x because version 13 onward uses a commercial license."
                    : "In .NET il bus è **MediatR 12.x** dietro `ICqrsEventPublisher` e `IDomainEventPublisher` di `lib/DotNetExtensions`; gli handler sono registrati per convenzione con `AddCqrsMediator` (Scrutor). MediatR resta alla 12.x perché dalla 13 la licenza è commerciale.",
                ["EnforcementDecision"] = english
                    ? $"In .NET: the `tests/{architectureTestsName}` project uses NetArchTest and runs with `dotnet test`."
                    : $"In .NET: progetto `tests/{architectureTestsName}` con NetArchTest, eseguito da `dotnet test`.",
                ["VerifyScope"] = string.Empty,
                ["NewComponentStackSteps"] = english
                    ? $"   - .NET: namespace `{coreName}.Component.{componentPlaceholder}Component.*`; no changes to `.csproj`, dependency injection or architecture tests are needed (they discover the component automatically)."
                    : $"   - .NET: namespace `{coreName}.Component.{componentPlaceholder}Component.*`; non servono modifiche a `.csproj`, dependency injection o test architetturali (scoprono il componente da soli).",
                ["UseCaseStackSteps"] = english
                    ? $"6. .NET: one file per type, namespace matches the folder; commands/queries inherit from `AbstractCommandEvent`/`AbstractQueryEvent`, handlers from `AbstractCommandEventHandler`/`AbstractQueryEventHandler` and are registered automatically. Add the test in `tests/{coreTestsName}/Component/{componentPlaceholder}Component/`."
                    : $"6. .NET: un file per tipo, namespace = cartella; command/query ereditano da `AbstractCommandEvent`/`AbstractQueryEvent`, l'handler da `AbstractCommandEventHandler`/`AbstractQueryEventHandler` ed è registrato automaticamente. Aggiungi il test in `tests/{coreTestsName}/Component/{componentPlaceholder}Component/`.",
                ["PortStackSteps"] = english
                    ? $"   - .NET: register the adapter in `src/{infrastructureName}/InfrastructureServiceCollectionExtensions.cs`; fakes in `tests/{coreTestsName}/Fakes/`."
                    : $"   - .NET: registra l'adapter in `src/{infrastructureName}/InfrastructureServiceCollectionExtensions.cs`; fake in `tests/{coreTestsName}/Fakes/`.",
                ["EventStackSteps"] = english
                    ? $"8. .NET: the event inherits from `AbstractDomainEvent`; the listener from `AbstractDomainEventHandler<{eventTypeParameter}>` and is registered automatically."
                    : $"8. .NET: l'evento eredita da `AbstractDomainEvent`; il listener da `AbstractDomainEventHandler<{eventTypeParameter}>` ed è registrato automaticamente.",
                ["GlossaryRows"] = BuildGlossaryRows(options, options.IncludeSample),
                ["SampleReadme"] = !options.IncludeSample ? string.Empty : english
                    ? $"\n## Sample component\n\n`{sampleName}Component` demonstrates a complete use case (command, query, event, port, adapter, test).\nRead `src/{coreName}/Component/{sampleName}Component/CLAUDE.md` for the recommended walkthrough and removal instructions.\n"
                    : $"\n## Componente di esempio\n\n`{sampleName}Component` mostra un caso completo (command, query, evento, port, adapter, test).\nLeggi `src/{coreName}/Component/{sampleName}Component/CLAUDE.md` per il percorso consigliato e per sapere come rimuoverlo.\n",
                ["RunCommands"] = BuildRunCommands(options),
                ["UserInterfaceList"] = BuildUserInterfaceList(options)
            };
            return values;
        }

        private static string BuildGlossaryRows(GenerationOptions options, bool includeSample)
        {
            var english = options.AiDocumentationLanguage == NaturalLanguage.English;
            var sampleName = options.CodeLanguage == NaturalLanguage.Italian ? "Nota" : "Note";
            var rows = new List<string>();
            if (includeSample)
            {
                rows.Add(english
                    ? $"| Note (sample) | `{sampleName}` | {sampleName}Component | A note with a required title and free text |"
                    : $"| Nota (esempio) | `{sampleName}` | {sampleName}Component | Appunto con titolo obbligatorio e testo libero |");
            }

            var toComplete = english ? "(to be completed)" : "(da compilare)";
            rows.AddRange(options.Components
                .Where(component => !includeSample || component != sampleName)
                .Select(component => $"| {toComplete} | | {component}Component | |"));
            if (rows.Count == 0)
            {
                rows.Add($"| {toComplete} | | | |");
            }
            return string.Join(Environment.NewLine, rows);
        }

        private static string BuildRunCommands(GenerationOptions options)
        {
            var lines = new List<string>();
            if (options.HasUserInterface(UserInterfaceKind.WebApi))
            {
                var comment = options.CommentsLanguage == NaturalLanguage.English
                    ? "API, Swagger at http://localhost:5080/swagger"
                    : "API, Swagger su http://localhost:5080/swagger";
                lines.Add($"dotnet run --project src/user-interface/{options.ProjectName}.Web.Api   # {comment}");
            }
            if (options.HasUserInterface(UserInterfaceKind.Cli))
            {
                var informationVerb = options.CodeLanguage == NaturalLanguage.Italian ? "informazioni" : "information";
                lines.Add($"dotnet run --project src/user-interface/{options.ProjectName}.Cli -- {informationVerb}");
            }
            return lines.Count == 0 ? string.Empty : string.Join(Environment.NewLine, lines) + Environment.NewLine;
        }

        private static string BuildUserInterfaceList(GenerationOptions options)
        {
            var english = options.AiDocumentationLanguage == NaturalLanguage.English;
            var componentPlaceholder = english ? "<Name>" : "<Nome>";
            var lines = new List<string>();
            if (options.HasUserInterface(UserInterfaceKind.WebApi))
            {
                lines.Add(english
                    ? $"- `{options.ProjectName}.Web.Api` — REST API (ASP.NET Core, controllers in `Controllers/{componentPlaceholder}Component/`)."
                    : $"- `{options.ProjectName}.Web.Api` — API REST (ASP.NET Core, controller in `Controllers/{componentPlaceholder}Component/`).");
            }
            if (options.HasUserInterface(UserInterfaceKind.Cli))
            {
                lines.Add(english
                    ? $"- `{options.ProjectName}.Cli` — command line (verbs in `Commands/`, registered in `Program.cs`)."
                    : $"- `{options.ProjectName}.Cli` — riga di comando (verbi in `Commands/`, registrati nel `Program.cs`).");
            }
            return string.Join(Environment.NewLine, lines);
        }
    }
}
