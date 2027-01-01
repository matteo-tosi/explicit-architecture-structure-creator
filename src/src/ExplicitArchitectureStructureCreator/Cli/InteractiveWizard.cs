using ExplicitArchitectureStructureCreator.Model;

namespace ExplicitArchitectureStructureCreator.Cli
{
    /// <summary>
    /// Asks only for the values not provided on the command line. Invalid answers are asked again, never thrown.
    /// </summary>
    internal sealed class InteractiveWizard
    {
        private readonly TextReader _input;
        private readonly TextWriter _output;

        public InteractiveWizard(TextReader input, TextWriter output)
        {
            _input = input;
            _output = output;
        }

        public GenerationOptions? Complete(ParsedArguments arguments)
        {
            var projectName = arguments.ProjectName;
            if (projectName == null || !NameValidator.TryValidateProjectName(projectName, out projectName, out _))
            {
                projectName = this.AskProjectName(arguments.ProjectName);
                if (projectName == null)
                {
                    return null;
                }
            }

            var outputDirectory = arguments.OutputDirectory
                ?? this.Ask("Folder where the project will be created", Directory.GetCurrentDirectory());
            if (outputDirectory == null)
            {
                return null;
            }

            var backend = arguments.Backend ?? this.AskBackend();
            if (backend == null)
            {
                return null;
            }

            var frontend = arguments.Frontend ?? this.AskFrontend();
            if (frontend == null)
            {
                return null;
            }

            var commentsLanguage = arguments.CommentsLanguage ?? this.AskLanguage("Generated comments language", "en");
            if (commentsLanguage == null)
            {
                return null;
            }

            var codeLanguage = arguments.CodeLanguage ?? this.AskLanguage("Generated code identifiers language", "en");
            if (codeLanguage == null)
            {
                return null;
            }

            var documentationLanguage = arguments.AiDocumentationLanguage ?? this.AskLanguage("AI documentation language", "it");
            if (documentationLanguage == null)
            {
                return null;
            }

            var components = arguments.Components ?? this.AskComponents();
            if (components == null)
            {
                return null;
            }

            IReadOnlyList<UserInterfaceKind> userInterfaces = new[] { UserInterfaceKind.WebApi };
            var includeSample = arguments.IncludeSample ?? true;

            if (backend == BackendLanguage.CSharp)
            {
                var askedUserInterfaces = arguments.UserInterfaces ?? this.AskUserInterfaces();
                if (askedUserInterfaces == null)
                {
                    return null;
                }

                userInterfaces = askedUserInterfaces;

                if (arguments.IncludeSample == null)
                {
                    var answer = this.AskYesNo("Generate the sample 'Note' component (recommended to learn the architecture)?", defaultValue: true);
                    if (answer == null)
                    {
                        return null;
                    }

                    includeSample = answer.Value;
                }
            }

            var includeWorkflow = arguments.IncludeWorkflow ?? true;
            if (arguments.IncludeWorkflow == null)
            {
                var answer = this.AskYesNo("Generate the agent workflow (subagents, /avvia-lavoro and /chiudi-lavoro, branch guard hooks, PR template)?", defaultValue: true);
                if (answer == null)
                {
                    return null;
                }

                includeWorkflow = answer.Value;
            }

            var productionBranch = arguments.ProductionBranch ?? WorkflowDefaults.PRODUCTION_BRANCH;
            var integrationBranch = arguments.IntegrationBranch ?? WorkflowDefaults.INTEGRATION_BRANCH;
            var agentModels = new Dictionary<WorkflowAgentRole, string>(WorkflowDefaults.DefaultModels());

            if (includeWorkflow)
            {
                _output.WriteLine();
                _output.WriteLine("Agent workflow: protected branches and the model of every subagent.");

                productionBranch = arguments.ProductionBranch ?? this.AskBranch("Production branch (protected: nobody commits or pushes on it)", productionBranch);
                if (productionBranch == null)
                {
                    return null;
                }

                integrationBranch = arguments.IntegrationBranch ?? this.AskBranch("Integration branch (protected: receives only pull requests)", integrationBranch);
                if (integrationBranch == null)
                {
                    return null;
                }

                foreach (var role in WorkflowDefaults.Roles)
                {
                    if (arguments.AgentModels.TryGetValue(role, out var providedModel))
                    {
                        agentModels[role] = providedModel;
                        continue;
                    }

                    var model = this.AskModel(role);
                    if (model == null)
                    {
                        return null;
                    }

                    agentModels[role] = model;
                }
            }

            return new GenerationOptions
            {
                ProjectName = projectName,
                OutputDirectory = Path.GetFullPath(outputDirectory),
                Backend = backend.Value,
                Frontend = frontend.Value,
                CommentsLanguage = commentsLanguage.Value,
                CodeLanguage = codeLanguage.Value,
                AiDocumentationLanguage = documentationLanguage.Value,
                Components = components,
                UserInterfaces = userInterfaces,
                IncludeSample = includeSample,
                DryRun = arguments.DryRun,
                IncludeWorkflow = includeWorkflow,
                ProductionBranch = productionBranch,
                IntegrationBranch = integrationBranch,
                AgentModels = agentModels
            };
        }

        /// <summary>
        /// Builds the options without asking anything (--yes): every missing value takes its default.
        /// </summary>
        public static GenerationOptions? FromArgumentsOnly(ParsedArguments arguments, TextWriter output)
        {
            if (!NameValidator.TryValidateProjectName(arguments.ProjectName, out var projectName, out var error))
            {
                output.WriteLine(error);
                return null;
            }

            return new GenerationOptions
            {
                ProjectName = projectName,
                OutputDirectory = Path.GetFullPath(arguments.OutputDirectory ?? Directory.GetCurrentDirectory()),
                Backend = arguments.Backend ?? BackendLanguage.CSharp,
                Frontend = arguments.Frontend ?? FrontendKind.None,
                CommentsLanguage = arguments.CommentsLanguage ?? NaturalLanguage.English,
                CodeLanguage = arguments.CodeLanguage ?? NaturalLanguage.English,
                AiDocumentationLanguage = arguments.AiDocumentationLanguage ?? NaturalLanguage.Italian,
                Components = arguments.Components ?? Array.Empty<string>(),
                UserInterfaces = arguments.UserInterfaces ?? new[] { UserInterfaceKind.WebApi },
                IncludeSample = arguments.IncludeSample ?? true,
                DryRun = arguments.DryRun,
                IncludeWorkflow = arguments.IncludeWorkflow ?? true,
                ProductionBranch = arguments.ProductionBranch ?? WorkflowDefaults.PRODUCTION_BRANCH,
                IntegrationBranch = arguments.IntegrationBranch ?? WorkflowDefaults.INTEGRATION_BRANCH,
                AgentModels = WorkflowDefaults.Roles.ToDictionary(
                    role => role,
                    role => arguments.AgentModels.TryGetValue(role, out var model) ? model : WorkflowDefaults.DefaultModel(role))
            };
        }

        private string? AskProjectName(string? invalidValue)
        {
            if (invalidValue != null && !NameValidator.TryValidateProjectName(invalidValue, out _, out var initialError))
            {
                _output.WriteLine(initialError);
            }

            while (true)
            {
                var answer = this.Ask("Project name (PascalCase, e.g. Shop or Acme.Shop)", defaultValue: null);
                if (answer == null)
                {
                    return null;
                }

                if (NameValidator.TryValidateProjectName(answer, out var projectName, out var error))
                {
                    return projectName;
                }

                _output.WriteLine(error);
            }
        }

        private BackendLanguage? AskBackend()
        {
            _output.WriteLine();
            _output.WriteLine("Backend language (decides the code style guardrails written in the project):");
            _output.WriteLine("  1) csharp - .NET 8 solution that builds, with tests, architecture tests and Claude Code instructions");
            _output.WriteLine("  2) php    - folders and Claude Code instructions, PSR-12 guardrails");
            _output.WriteLine("  3) python - folders and Claude Code instructions, PEP 8 guardrails");
            _output.WriteLine("  4) java   - folders and Claude Code instructions, Google Java Style guardrails");

            while (true)
            {
                var answer = this.Ask("Backend [1-4]", "1");
                if (answer == null)
                {
                    return null;
                }

                switch (answer)
                {
                    case "1":
                        return BackendLanguage.CSharp;
                    case "2":
                        return BackendLanguage.Php;
                    case "3":
                        return BackendLanguage.Python;
                    case "4":
                        return BackendLanguage.Java;
                }

                if (CommandLineParser.TryParseBackend(answer, out var backend))
                {
                    return backend;
                }

                _output.WriteLine("Please answer a number from 1 to 4.");
            }
        }

        private FrontendKind? AskFrontend()
        {
            _output.WriteLine();
            _output.WriteLine("Frontend (decides the code style guardrails of the user interface):");
            _output.WriteLine("  0) none");
            _output.WriteLine("  1) blazor");
            _output.WriteLine("  2) angular");
            _output.WriteLine("  3) react");
            _output.WriteLine("  4) vue");

            while (true)
            {
                var answer = this.Ask("Frontend [0-4]", "0");
                if (answer == null)
                {
                    return null;
                }

                switch (answer)
                {
                    case "0":
                        return FrontendKind.None;
                    case "1":
                        return FrontendKind.Blazor;
                    case "2":
                        return FrontendKind.Angular;
                    case "3":
                        return FrontendKind.React;
                    case "4":
                        return FrontendKind.Vue;
                }

                if (CommandLineParser.TryParseFrontend(answer, out var frontend))
                {
                    return frontend;
                }

                _output.WriteLine("Please answer a number from 0 to 4.");
            }
        }

        private NaturalLanguage? AskLanguage(string question, string defaultValue)
        {
            while (true)
            {
                var answer = this.Ask($"{question} (it = Italian, en = English)", defaultValue);
                if (answer == null)
                {
                    return null;
                }

                if (CommandLineParser.TryParseNaturalLanguage(answer, out var language))
                {
                    return language;
                }

                _output.WriteLine("Please answer it or en.");
            }
        }

        private IReadOnlyList<string>? AskComponents()
        {
            _output.WriteLine();
            _output.WriteLine("Components are the business areas (bounded contexts) of the application, e.g. Billing, Catalog, Customer.");
            _output.WriteLine("You can leave it empty and add them later with the Claude Code command /nuovo-componente.");

            while (true)
            {
                var answer = this.Ask("Component names, comma separated", string.Empty);
                if (answer == null)
                {
                    return null;
                }

                if (NameValidator.TryParseComponentList(answer, out var components, out var errors))
                {
                    return components;
                }

                foreach (var error in errors)
                {
                    _output.WriteLine(error);
                }
            }
        }

        private IReadOnlyList<UserInterfaceKind>? AskUserInterfaces()
        {
            while (true)
            {
                var answer = this.Ask("User interfaces to generate (webapi, cli or webapi,cli)", "webapi");
                if (answer == null)
                {
                    return null;
                }

                if (CommandLineParser.TryParseUserInterfaces(answer, out var userInterfaces, out var error))
                {
                    return userInterfaces;
                }

                _output.WriteLine(error);
            }
        }

        private string? AskBranch(string question, string defaultValue)
        {
            while (true)
            {
                var answer = this.Ask(question, defaultValue);
                if (answer == null)
                {
                    return null;
                }

                if (WorkflowValidator.TryValidateBranchName(answer, out var error))
                {
                    return answer;
                }

                _output.WriteLine(error);
            }
        }

        private string? AskModel(WorkflowAgentRole role)
        {
            while (true)
            {
                var answer = this.Ask($"Model of the {WorkflowDefaults.CommandLineName(role)} subagent", WorkflowDefaults.DefaultModel(role));
                if (answer == null)
                {
                    return null;
                }

                if (WorkflowValidator.TryValidateModelName(answer, out var error))
                {
                    return answer;
                }

                _output.WriteLine(error);
            }
        }

        private bool? AskYesNo(string question, bool defaultValue)
        {
            while (true)
            {
                var answer = this.Ask($"{question} [y/n]", defaultValue ? "y" : "n");
                if (answer == null)
                {
                    return null;
                }

                switch (answer.ToLowerInvariant())
                {
                    case "y" or "yes" or "s" or "si":
                        return true;

                    case "n" or "no":
                        return false;
                }

                _output.WriteLine("Please answer y or n.");
            }
        }

        /// <summary>
        /// Returns the trimmed answer, the default value on an empty answer, or null when the input is closed.
        /// </summary>
        private string? Ask(string question, string? defaultValue)
        {
            _output.Write(string.IsNullOrEmpty(defaultValue) ? $"{question}: " : $"{question} (default: {defaultValue}): ");

            var answer = _input.ReadLine();
            if (answer == null)
            {
                _output.WriteLine();
                return null;
            }

            answer = answer.Trim();

            return answer.Length == 0 && defaultValue != null ? defaultValue : answer;
        }
    }
}
