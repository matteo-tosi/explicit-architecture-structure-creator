using System.Text;
using ExplicitArchitectureStructureCreator.Model;

namespace ExplicitArchitectureStructureCreator.Generation
{
    /// <summary>
    /// The agent workflow shared by every profile: subagents, flow commands, branch guard hooks,
    /// permissions, rules, the workflow document and the pull request template.
    /// </summary>
    internal static class WorkflowPlan
    {
        private const string TEMPLATE_FOLDER = "Common/Workflow";

        private static readonly (WorkflowAgentRole Role, string FileName)[] _agents =
        {
            (WorkflowAgentRole.Planner, "planner"),
            (WorkflowAgentRole.Architect, "architect"),
            (WorkflowAgentRole.Reviewer, "reviewer"),
            (WorkflowAgentRole.Implementer, "implementer"),
            (WorkflowAgentRole.Verifier, "verifier"),
            (WorkflowAgentRole.DocWriter, "doc-writer"),
            (WorkflowAgentRole.GitPublisher, "git-publisher")
        };

        /// <summary>
        /// Agent names are lowercase words separated by hyphens: "Acme.Shop" becomes "acme-shop".
        /// </summary>
        public static string BuildSlug(string projectName)
        {
            var builder = new StringBuilder();

            foreach (var character in projectName)
            {
                if (char.IsAsciiLetterOrDigit(character))
                {
                    builder.Append(char.ToLowerInvariant(character));
                }
                else if (builder.Length > 0 && builder[^1] != '-')
                {
                    builder.Append('-');
                }
            }

            return builder.ToString().Trim('-');
        }

        public static IReadOnlyDictionary<string, string> BuildValues(GenerationOptions options, string? dotNetSolutionPath)
        {
            var values = new Dictionary<string, string>
            {
                ["ProjectSlug"] = BuildSlug(options.ProjectName),
                ["ProductionBranch"] = options.ProductionBranch,
                ["IntegrationBranch"] = options.IntegrationBranch,
                ["PullRequestChecks"] = BuildPullRequestChecks(options, dotNetSolutionPath)
            };

            foreach (var (role, fileName) in _agents)
            {
                values[$"Model{RoleKey(role)}"] = options.AgentModels.TryGetValue(role, out var model) ? model : WorkflowDefaults.DefaultModel(role);
            }

            return values;
        }

        public static void Plan(PlanBuilder plan, GenerationOptions options)
        {
            if (!options.IncludeWorkflow)
            {
                return;
            }

            var slug = BuildSlug(options.ProjectName);

            foreach (var (_, fileName) in _agents)
            {
                _ = plan.File($".claude/agents/{slug}-{fileName}.md", $"{TEMPLATE_FOLDER}/agents/{fileName}.md");
            }

            _ = plan
                .File(".claude/commands/avvia-lavoro.md", $"{TEMPLATE_FOLDER}/commands/avvia-lavoro.md")
                .File(".claude/commands/chiudi-lavoro.md", $"{TEMPLATE_FOLDER}/commands/chiudi-lavoro.md")
                .File(".claude/hooks/guard-protected-branches.js", $"{TEMPLATE_FOLDER}/hooks/guard-protected-branches.js")
                .File(".claude/hooks/guard-protected-files.js", $"{TEMPLATE_FOLDER}/hooks/guard-protected-files.js")
                .File(".claude/settings.json", $"{TEMPLATE_FOLDER}/settings.json")
                .File($".claude/rules/{slug}-workflow.md", $"{TEMPLATE_FOLDER}/rules/workflow.md")
                .File("docs/standard/WORKFLOW_AGENTI.md", $"{TEMPLATE_FOLDER}/docs/WORKFLOW_AGENTI.md")
                .File(".github/pull_request_template.md", $"{TEMPLATE_FOLDER}/github/pull_request_template.md");
        }

        private static string RoleKey(WorkflowAgentRole role) => role.ToString();

        private static string BuildPullRequestChecks(GenerationOptions options, string? dotNetSolutionPath)
        {
            if (dotNetSolutionPath != null)
            {
                return string.Join(
                    Environment.NewLine,
                    $"- [ ] `dotnet build {dotNetSolutionPath}`",
                    $"- [ ] `dotnet test {dotNetSolutionPath}`",
                    $"- [ ] `dotnet format {dotNetSolutionPath} --verify-no-changes`");
            }

            var english = options.AiDocumentationLanguage == NaturalLanguage.English;
            return english
                ? "- [ ] Tests and architecture checks listed in `CLAUDE.md`\n- [ ] Code format check listed in `docs/standard/`"
                : "- [ ] Test e controlli architetturali indicati in `CLAUDE.md`\n- [ ] Verifica del formato indicata in `docs/standard/`";
        }
    }
}
