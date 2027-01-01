using ExplicitArchitectureStructureCreator.Model;

namespace ExplicitArchitectureStructureCreator.Cli
{
    /// <summary>
    /// Values received from the command line. Null means "not provided": the wizard will ask for it.
    /// </summary>
    internal sealed class ParsedArguments
    {
        public string? ProjectName { get; set; }
        public string? OutputDirectory { get; set; }
        public BackendLanguage? Backend { get; set; }
        public FrontendKind? Frontend { get; set; }
        public NaturalLanguage? CommentsLanguage { get; set; }
        public NaturalLanguage? CodeLanguage { get; set; }
        public NaturalLanguage? AiDocumentationLanguage { get; set; }
        public IReadOnlyList<string>? Components { get; set; }
        public IReadOnlyList<UserInterfaceKind>? UserInterfaces { get; set; }
        public bool? IncludeSample { get; set; }
        public bool? IncludeWorkflow { get; set; }
        public string? ProductionBranch { get; set; }
        public string? IntegrationBranch { get; set; }
        public Dictionary<WorkflowAgentRole, string> AgentModels { get; } = new();
        public bool DryRun { get; set; }
        public bool NonInteractive { get; set; }
        public bool ShowHelp { get; set; }
        public List<string> Errors { get; } = new();
    }

    internal static class CommandLineParser
    {
        public const string HELP_TEXT = """
            Usage: ExplicitArchitectureStructureCreator [options]

            Every option is optional: missing values are asked by the interactive wizard.

              -n, --name <Name>             Project name in PascalCase (e.g. Shop or Acme.Shop)
              -o, --output <path>           Folder where the project folder is created (default: current folder)
              -b, --backend <csharp|php|python|java>
                                            csharp = .NET 8 solution that builds and tests (default)
                                            others = folders + Claude Code instructions + code style guardrails
              -f, --frontend <none|blazor|angular|react|vue>
                                            Frontend whose code style guardrails are generated (default: none)
                  --comments-language <it|en>  Language of generated comments (default: en)
                  --code-language <it|en>      Language of generated identifiers and diagnostics (default: en)
                  --ai-docs-language <it|en>   Language of documentation and AI guardrails (default: it)
              -p, --profile <dotnet>        Deprecated alias of '--backend csharp'
              -c, --components <A,B>        Comma separated component (bounded context) names
              -u, --ui <webapi,cli>         .NET user interfaces to generate (default: webapi)
                  --no-sample               Do not generate the sample 'Note' component
                  --no-workflow             Do not generate the agent workflow (subagents, flow commands, hooks, PR template)
                  --production-branch <name>   Protected production branch of the workflow (default: main)
                  --integration-branch <name>  Protected integration branch, target of the PRs (default: staging)
                  --model-<role> <model>       Model of a workflow subagent. Roles: planner, architect, reviewer (default: sonnet),
                                               implementer, verifier, doc-writer, git-publisher (default: haiku)
                  --dry-run                 Show what would be created without writing anything
              -y, --yes                     Non interactive: use defaults for every missing value
              -h, --help                    Show this help
            """;

        public static ParsedArguments Parse(IReadOnlyList<string> args)
        {
            var result = new ParsedArguments();

            for (var index = 0; index < args.Count; index++)
            {
                var argument = args[index];

                switch (argument)
                {
                    case "-h" or "--help" or "/?":
                        result.ShowHelp = true;
                        break;

                    case "-n" or "--name":
                        result.ProjectName = ReadValue(args, ref index, argument, result);
                        break;

                    case "-o" or "--output":
                        result.OutputDirectory = ReadValue(args, ref index, argument, result);
                        break;

                    case "-b" or "--backend":
                        var backend = ReadValue(args, ref index, argument, result);
                        if (backend != null)
                        {
                            if (TryParseBackend(backend, out var backendLanguage))
                            {
                                result.Backend = backendLanguage;
                            }
                            else
                            {
                                result.Errors.Add($"Unknown backend '{backend}'. Allowed values: csharp, php, python, java.");
                            }
                        }
                        break;

                    case "-f" or "--frontend":
                        var frontend = ReadValue(args, ref index, argument, result);
                        if (frontend != null)
                        {
                            if (TryParseFrontend(frontend, out var frontendKind))
                            {
                                result.Frontend = frontendKind;
                            }
                            else
                            {
                                result.Errors.Add($"Unknown frontend '{frontend}'. Allowed values: none, blazor, angular, react, vue.");
                            }
                        }
                        break;

                    case "--comments-language" or "--code-language" or "--ai-docs-language":
                        var languageValue = ReadValue(args, ref index, argument, result);
                        if (languageValue != null)
                        {
                            if (!TryParseNaturalLanguage(languageValue, out var language))
                            {
                                result.Errors.Add($"Unknown language '{languageValue}'. Allowed values: it, en.");
                            }
                            else if (argument == "--comments-language")
                            {
                                result.CommentsLanguage = language;
                            }
                            else if (argument == "--code-language")
                            {
                                result.CodeLanguage = language;
                            }
                            else
                            {
                                result.AiDocumentationLanguage = language;
                            }
                        }
                        break;

                    case "-p" or "--profile":
                        var profile = ReadValue(args, ref index, argument, result);
                        if (profile != null)
                        {
                            if (TryParseProfile(profile, out _))
                            {
                                result.Backend = BackendLanguage.CSharp;
                            }
                            else
                            {
                                result.Errors.Add($"Unknown profile '{profile}'. Use --backend <csharp|php|python|java> instead.");
                            }
                        }
                        break;

                    case "-c" or "--components":
                        var components = ReadValue(args, ref index, argument, result);
                        if (components != null)
                        {
                            if (NameValidator.TryParseComponentList(components, out var componentList, out var componentErrors))
                            {
                                result.Components = componentList;
                            }
                            else
                            {
                                result.Errors.AddRange(componentErrors);
                            }
                        }
                        break;

                    case "-u" or "--ui":
                        var userInterfaces = ReadValue(args, ref index, argument, result);
                        if (userInterfaces != null)
                        {
                            if (TryParseUserInterfaces(userInterfaces, out var userInterfaceList, out var error))
                            {
                                result.UserInterfaces = userInterfaceList;
                            }
                            else
                            {
                                result.Errors.Add(error);
                            }
                        }
                        break;

                    case "--no-sample":
                        result.IncludeSample = false;
                        break;

                    case "--no-workflow":
                        result.IncludeWorkflow = false;
                        break;

                    case "--production-branch" or "--integration-branch":
                        var branch = ReadValue(args, ref index, argument, result);
                        if (branch != null)
                        {
                            if (!WorkflowValidator.TryValidateBranchName(branch, out var branchError))
                            {
                                result.Errors.Add($"Invalid value '{branch}' for '{argument}'. {branchError}");
                            }
                            else if (argument == "--production-branch")
                            {
                                result.ProductionBranch = branch;
                            }
                            else
                            {
                                result.IntegrationBranch = branch;
                            }
                        }
                        break;

                    case "--dry-run":
                        result.DryRun = true;
                        break;

                    case "-y" or "--yes":
                        result.NonInteractive = true;
                        break;

                    case var modelOption when TryParseModelOption(modelOption, out var role):
                        var model = ReadValue(args, ref index, argument, result);
                        if (model != null)
                        {
                            if (WorkflowValidator.TryValidateModelName(model, out var modelError))
                            {
                                result.AgentModels[role] = model;
                            }
                            else
                            {
                                result.Errors.Add($"Invalid model '{model}' for '{argument}'. {modelError}");
                            }
                        }
                        break;

                    default:
                        result.Errors.Add($"Unknown option '{argument}'. Use --help to see the available options.");
                        break;
                }
            }

            return result;
        }

        private static bool TryParseModelOption(string argument, out WorkflowAgentRole role)
        {
            const string PREFIX = "--model-";
            role = default;

            if (!argument.StartsWith(PREFIX, StringComparison.Ordinal))
            {
                return false;
            }

            var name = argument[PREFIX.Length..];
            foreach (var candidate in WorkflowDefaults.Roles)
            {
                if (WorkflowDefaults.CommandLineName(candidate) == name)
                {
                    role = candidate;
                    return true;
                }
            }

            return false;
        }

        public static bool TryParseNaturalLanguage(string value, out NaturalLanguage language)
        {
            switch (value.Trim().ToLowerInvariant())
            {
                case "it" or "italian":
                    language = NaturalLanguage.Italian;
                    return true;
                case "en" or "english":
                    language = NaturalLanguage.English;
                    return true;
                default:
                    language = default;
                    return false;
            }
        }

        public static bool TryParseProfile(string value, out ProfileKind profile)
        {
            switch (value.Trim().ToLowerInvariant())
            {
                case "dotnet" or ".net" or "net":
                    profile = ProfileKind.DotNet;
                    return true;

                default:
                    profile = default;
                    return false;
            }
        }

        public static bool TryParseBackend(string value, out BackendLanguage backend)
        {
            switch (value.Trim().ToLowerInvariant())
            {
                case "csharp" or "c#" or "cs" or "dotnet" or ".net":
                    backend = BackendLanguage.CSharp;
                    return true;

                case "php":
                    backend = BackendLanguage.Php;
                    return true;

                case "python" or "py":
                    backend = BackendLanguage.Python;
                    return true;

                case "java":
                    backend = BackendLanguage.Java;
                    return true;

                default:
                    backend = default;
                    return false;
            }
        }

        public static bool TryParseFrontend(string value, out FrontendKind frontend)
        {
            switch (value.Trim().ToLowerInvariant())
            {
                case "none" or "no":
                    frontend = FrontendKind.None;
                    return true;

                case "blazor":
                    frontend = FrontendKind.Blazor;
                    return true;

                case "angular":
                    frontend = FrontendKind.Angular;
                    return true;

                case "react":
                    frontend = FrontendKind.React;
                    return true;

                case "vue":
                    frontend = FrontendKind.Vue;
                    return true;

                default:
                    frontend = default;
                    return false;
            }
        }

        public static bool TryParseUserInterfaces(string value, out IReadOnlyList<UserInterfaceKind> userInterfaces, out string error)
        {
            var result = new List<UserInterfaceKind>();
            error = string.Empty;

            foreach (var item in value.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries))
            {
                UserInterfaceKind? kind = item.ToLowerInvariant() switch
                {
                    "webapi" or "api" => UserInterfaceKind.WebApi,
                    "cli" => UserInterfaceKind.Cli,
                    _ => null
                };

                if (kind == null)
                {
                    error = $"Unknown user interface '{item}'. Allowed values: webapi, cli.";
                    userInterfaces = Array.Empty<UserInterfaceKind>();
                    return false;
                }

                if (!result.Contains(kind.Value))
                {
                    result.Add(kind.Value);
                }
            }

            if (result.Count == 0)
            {
                error = "At least one user interface is required (webapi, cli).";
            }

            userInterfaces = result;
            return result.Count > 0;
        }

        private static string? ReadValue(IReadOnlyList<string> args, ref int index, string option, ParsedArguments result)
        {
            if (index + 1 >= args.Count || args[index + 1].StartsWith('-'))
            {
                result.Errors.Add($"Option '{option}' requires a value.");
                return null;
            }

            index++;
            return args[index];
        }
    }
}
