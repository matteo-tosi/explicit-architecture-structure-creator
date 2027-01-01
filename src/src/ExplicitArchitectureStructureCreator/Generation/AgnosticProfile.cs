using ExplicitArchitectureStructureCreator.Model;
using ExplicitArchitectureStructureCreator.Templates;

namespace ExplicitArchitectureStructureCreator.Generation
{
    /// <summary>
    /// Language neutral structure (PHP, TypeScript, frontend, ...): folders and Claude Code instructions only, no code.
    /// </summary>
    internal sealed class AgnosticProfile : IStructureProfile
    {
        private const string PROFILE_FOLDER = "Agnostic";
        private const string GIT_KEEP = ".gitkeep";
        private const string CORE = "src/Core";
        private const string INFRASTRUCTURE = "src/Infrastructure";
        private const string USER_INTERFACE = "src/UserInterface";
        private const string TESTS = "tests";

        private readonly TemplateRepository _templates;

        public AgnosticProfile(TemplateRepository templates)
        {
            _templates = templates;
        }

        public ProfileKind Kind => ProfileKind.Agnostic;

        public IReadOnlyList<GeneratedItem> Plan(GenerationOptions options)
        {
            var plan = new PlanBuilder(_templates, BuildValues(options), PROFILE_FOLDER, options.AiDocumentationLanguage);

            _ = plan
                .File("CLAUDE.md", "Common/CLAUDE.md", notes: "Root")
                .File("README.md", "Agnostic/README.md")
                .File("docs/architettura/EXPLICIT_ARCHITECTURE.md", "Common/docs/EXPLICIT_ARCHITECTURE.md")
                .File("docs/architettura/CONVENZIONI_NAMING.md", "Common/docs/CONVENZIONI_NAMING.md", notes: "Naming")
                .File("docs/architettura/ENFORCEMENT.md", "Agnostic/ENFORCEMENT.md")
                .File("docs/adr/0000-template.md", "Common/docs/adr/0000-template.md")
                .File("docs/adr/0001-scelte-architetturali.md", "Common/docs/adr/0001-scelte-architetturali.md")
                .File("docs/LINGUAGGIO_UBIQUO.md", "Common/docs/LINGUAGGIO_UBIQUO.md");

            foreach (var command in CommonPlan.SlashCommands)
            {
                _ = plan.File($".claude/commands/{command}.md", $"Common/commands/{command}.md");
            }

            _ = plan
                .File($"{CORE}/CLAUDE.md", "Common/Core/CLAUDE.md")
                .File($"{CORE}/Component/CLAUDE.md", "Common/Component/CLAUDE.md")
                .File($"{CORE}/Port/CLAUDE.md", "Common/Port/CLAUDE.md")
                .File($"{CORE}/SharedKernel/CLAUDE.md", "Common/SharedKernel/CLAUDE.md")
                .Content($"{CORE}/SharedKernel/ValueObject/{GIT_KEEP}", string.Empty)
                .File($"{INFRASTRUCTURE}/CLAUDE.md", "Common/Infrastructure/CLAUDE.md")
                .Content($"{INFRASTRUCTURE}/Persistence/{GIT_KEEP}", string.Empty)
                .File($"{USER_INTERFACE}/CLAUDE.md", "Common/UserInterface/CLAUDE.md")
                .Content($"{USER_INTERFACE}/Api/{GIT_KEEP}", string.Empty)
                .Content($"{USER_INTERFACE}/Cli/{GIT_KEEP}", string.Empty)
                .Content($"{USER_INTERFACE}/Website/{GIT_KEEP}", string.Empty)
                .File($"{TESTS}/CLAUDE.md", "Common/Tests/CLAUDE.md")
                .Content($"{TESTS}/Architecture/{GIT_KEEP}", string.Empty);

            GuardrailPlan.Plan(plan, options, options.Components, $"{USER_INTERFACE}/Website");
            WorkflowPlan.Plan(plan, options);

            foreach (var component in options.Components)
            {
                var componentFolder = $"{CORE}/Component/{component}Component";
                var componentValues = new Dictionary<string, string> { ["ComponentName"] = component };

                _ = plan
                    .File($"{componentFolder}/CLAUDE.md", "Common/Component/ComponentCard.md", extraValues: componentValues)
                    .File($"{componentFolder}/Application/CLAUDE.md", "Common/Component/Application.md", extraValues: componentValues)
                    .File($"{componentFolder}/Domain/CLAUDE.md", "Common/Component/Domain.md", extraValues: componentValues);

                foreach (var folder in new[] { "Application/Command", "Application/Query", "Application/Listener", "Application/Repository" })
                {
                    _ = plan.Content($"{componentFolder}/{folder}/{GIT_KEEP}", string.Empty);
                }

                _ = plan
                    .Content($"{CORE}/SharedKernel/Component/{component}Component/{GIT_KEEP}", string.Empty)
                    .Content($"{TESTS}/Core/Component/{component}Component/{GIT_KEEP}", string.Empty);
            }

            return plan.Items;
        }

        private static Dictionary<string, string> BuildValues(GenerationOptions options)
        {
            var values = new Dictionary<string, string>
            {
                ["ProjectName"] = options.ProjectName,
                ["CorePath"] = CORE,
                ["InfrastructurePath"] = INFRASTRUCTURE,
                ["UserInterfacePath"] = USER_INTERFACE,
                ["TestsPath"] = TESTS,
                ["Date"] = DateTime.Today.ToString("yyyy-MM-dd"),
                ["StackNotes"] = string.Empty
            };

            foreach (var (key, value) in ProfileDocumentation.GetAgnosticValues(options))
            {
                values[key] = value;
            }

            foreach (var (key, value) in LocalizationValues.Build(options))
            {
                values[key] = value;
            }

            foreach (var (key, value) in GuardrailPlan.BuildValues(options, dotNetSolutionPath: null))
            {
                values[key] = value;
            }

            foreach (var (key, value) in WorkflowPlan.BuildValues(options, dotNetSolutionPath: null))
            {
                values[key] = value;
            }

            return values;
        }
    }
}
