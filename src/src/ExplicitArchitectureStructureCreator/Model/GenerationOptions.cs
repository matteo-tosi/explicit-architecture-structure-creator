namespace ExplicitArchitectureStructureCreator.Model
{
    internal enum ProfileKind
    {
        DotNet,
        Agnostic
    }

    internal enum UserInterfaceKind
    {
        WebApi,
        Cli
    }

    internal enum BackendLanguage
    {
        CSharp,
        Php,
        Python,
        Java
    }

    internal enum FrontendKind
    {
        None,
        Blazor,
        Angular,
        React,
        Vue
    }

    internal enum WorkflowAgentRole
    {
        Planner,
        Architect,
        Reviewer,
        Implementer,
        Verifier,
        DocWriter,
        GitPublisher
    }

    internal static class WorkflowDefaults
    {
        public const string PRODUCTION_BRANCH = "main";
        public const string INTEGRATION_BRANCH = "staging";

        public static IReadOnlyList<WorkflowAgentRole> Roles { get; } = Enum.GetValues<WorkflowAgentRole>();

        /// <summary>
        /// Decision, analysis, planning and review use the more capable model; pure execution uses the lighter one.
        /// </summary>
        public static string DefaultModel(WorkflowAgentRole role)
            => role is WorkflowAgentRole.Planner or WorkflowAgentRole.Architect or WorkflowAgentRole.Reviewer ? "sonnet" : "haiku";

        /// <summary>
        /// Name used on the command line (--model-&lt;name&gt;) and in the wizard.
        /// </summary>
        public static string CommandLineName(WorkflowAgentRole role)
            => role switch
            {
                WorkflowAgentRole.Planner => "planner",
                WorkflowAgentRole.Architect => "architect",
                WorkflowAgentRole.Reviewer => "reviewer",
                WorkflowAgentRole.Implementer => "implementer",
                WorkflowAgentRole.Verifier => "verifier",
                WorkflowAgentRole.DocWriter => "doc-writer",
                WorkflowAgentRole.GitPublisher => "git-publisher",
                _ => throw new ArgumentOutOfRangeException(nameof(role), role, "Unsupported workflow agent role.")
            };

        public static IReadOnlyDictionary<WorkflowAgentRole, string> DefaultModels()
            => Roles.ToDictionary(role => role, DefaultModel);
    }

    internal sealed record GenerationOptions
    {
        public required string ProjectName { get; init; }
        public required string OutputDirectory { get; init; }
        public BackendLanguage Backend { get; init; } = BackendLanguage.CSharp;
        public FrontendKind Frontend { get; init; } = FrontendKind.None;
        public NaturalLanguage CommentsLanguage { get; init; } = NaturalLanguage.English;
        public NaturalLanguage CodeLanguage { get; init; } = NaturalLanguage.English;
        public NaturalLanguage AiDocumentationLanguage { get; init; } = NaturalLanguage.Italian;

        /// <summary>
        /// Only C# has a generated, buildable solution; every other backend language gets the language neutral structure.
        /// </summary>
        public ProfileKind Profile => this.Backend == BackendLanguage.CSharp ? ProfileKind.DotNet : ProfileKind.Agnostic;

        public IReadOnlyList<string> Components { get; init; } = Array.Empty<string>();
        public IReadOnlyList<UserInterfaceKind> UserInterfaces { get; init; } = new[] { UserInterfaceKind.WebApi };
        public bool IncludeSample { get; init; } = true;
        public bool DryRun { get; init; }

        /// <summary>
        /// Subagents, flow commands, branch guard hooks and permissions of the agent workflow.
        /// </summary>
        public bool IncludeWorkflow { get; init; } = true;
        public string ProductionBranch { get; init; } = WorkflowDefaults.PRODUCTION_BRANCH;
        public string IntegrationBranch { get; init; } = WorkflowDefaults.INTEGRATION_BRANCH;
        public IReadOnlyDictionary<WorkflowAgentRole, string> AgentModels { get; init; } = WorkflowDefaults.DefaultModels();

        public string ProjectDirectory => Path.Combine(this.OutputDirectory, this.ProjectName);

        public bool HasUserInterface(UserInterfaceKind kind) => this.UserInterfaces.Contains(kind);
    }
}
