using System.Text.Json;
using ExplicitArchitectureStructureCreator.Generation;
using ExplicitArchitectureStructureCreator.Model;
using ExplicitArchitectureStructureCreator.Templates;

namespace ExplicitArchitectureStructureCreator.Tests.Generation
{
    [TestClass]
    public sealed class WorkflowPlanTest
    {
        private static readonly TemplateRepository _templates = new();

        private static readonly string[] _agentNames =
        {
            "planner", "architect", "reviewer", "implementer", "verifier", "doc-writer", "git-publisher"
        };

        [DataTestMethod]
        [DataRow((int)BackendLanguage.CSharp, (int)NaturalLanguage.Italian)]
        [DataRow((int)BackendLanguage.CSharp, (int)NaturalLanguage.English)]
        [DataRow((int)BackendLanguage.Python, (int)NaturalLanguage.Italian)]
        [DataRow((int)BackendLanguage.Java, (int)NaturalLanguage.English)]
        public void Plan_GeneratesTheWholeWorkflow(int backendValue, int documentationValue)
        {
            var items = Plan(Options((BackendLanguage)backendValue, (NaturalLanguage)documentationValue));
            var paths = items.Select(item => item.RelativePath).ToList();

            foreach (var agent in _agentNames)
            {
                CollectionAssert.Contains(paths, $".claude/agents/shop-{agent}.md");
            }

            foreach (var expected in new[]
            {
                ".claude/commands/avvia-lavoro.md",
                ".claude/commands/chiudi-lavoro.md",
                ".claude/hooks/guard-protected-branches.js",
                ".claude/hooks/guard-protected-files.js",
                ".claude/settings.json",
                ".claude/rules/shop-workflow.md",
                "docs/standard/WORKFLOW_AGENTI.md",
                ".github/pull_request_template.md"
            })
            {
                CollectionAssert.Contains(paths, expected);
            }

            Assert.AreEqual(paths.Count, paths.Distinct(StringComparer.OrdinalIgnoreCase).Count());
            Assert.IsFalse(items.Any(item => item.Content?.Contains("{{", StringComparison.Ordinal) == true && !item.RelativePath.EndsWith(".js", StringComparison.Ordinal)));
        }

        [TestMethod]
        public void Plan_WhenWorkflowIsExcluded_GeneratesNoWorkflowFile()
        {
            var paths = Plan(Options(BackendLanguage.CSharp, NaturalLanguage.Italian) with { IncludeWorkflow = false })
                .Select(item => item.RelativePath)
                .ToList();

            Assert.IsFalse(paths.Any(path => path.StartsWith(".claude/agents/", StringComparison.Ordinal)));
            Assert.IsFalse(paths.Any(path => path.StartsWith(".claude/hooks/", StringComparison.Ordinal)));
            Assert.IsFalse(paths.Contains(".claude/settings.json"));
            Assert.IsFalse(paths.Contains(".claude/commands/chiudi-lavoro.md"));
            Assert.IsFalse(paths.Contains("docs/standard/WORKFLOW_AGENTI.md"));
            Assert.IsFalse(paths.Contains(".github/pull_request_template.md"));
            CollectionAssert.Contains(paths, ".claude/commands/nuovo-componente.md");
        }

        [TestMethod]
        public void Plan_WritesTheChosenModelOfEveryAgent()
        {
            var models = WorkflowDefaults.Roles.ToDictionary(role => role, role => "model-" + WorkflowDefaults.CommandLineName(role));
            var items = Plan(Options(BackendLanguage.CSharp, NaturalLanguage.Italian) with { AgentModels = models });

            foreach (var agent in _agentNames)
            {
                var content = Content(items, $".claude/agents/shop-{agent}.md");
                StringAssert.Contains(content, $"\nmodel: model-{agent}\n");
                StringAssert.Contains(content, $"name: shop-{agent}\n");
            }

            var workflowDocument = Content(items, "docs/standard/WORKFLOW_AGENTI.md");
            StringAssert.Contains(workflowDocument, "model-planner");
            StringAssert.Contains(workflowDocument, "model-git-publisher");
        }

        [TestMethod]
        public void Plan_UsesTheDefaultModelsWhenNoneAreChosen()
        {
            var items = Plan(Options(BackendLanguage.Php, NaturalLanguage.English));

            StringAssert.Contains(Content(items, ".claude/agents/shop-planner.md"), "\nmodel: sonnet\n");
            StringAssert.Contains(Content(items, ".claude/agents/shop-reviewer.md"), "\nmodel: sonnet\n");
            StringAssert.Contains(Content(items, ".claude/agents/shop-implementer.md"), "\nmodel: haiku\n");
            StringAssert.Contains(Content(items, ".claude/agents/shop-git-publisher.md"), "\nmodel: haiku\n");
        }

        [TestMethod]
        public void Plan_UsesTheChosenBranchesEverywhere()
        {
            var items = Plan(Options(BackendLanguage.CSharp, NaturalLanguage.Italian) with { ProductionBranch = "master", IntegrationBranch = "develop" });

            StringAssert.Contains(Content(items, ".claude/hooks/guard-protected-branches.js"), "const PROTECTED = ['master', 'develop'];");
            StringAssert.Contains(Content(items, ".claude/hooks/guard-protected-branches.js"), "const MERGE_ONLY_BASE = 'develop';");
            StringAssert.Contains(Content(items, ".claude/hooks/guard-protected-files.js"), "const PROTECTED = ['master', 'develop'];");
            StringAssert.Contains(Content(items, ".claude/commands/avvia-lavoro.md"), "git switch -c <tipo>/<slug> origin/develop");
            StringAssert.Contains(Content(items, ".claude/agents/shop-git-publisher.md"), "gh pr create --base develop");
            StringAssert.Contains(Content(items, ".github/pull_request_template.md"), "`develop`");

            var settings = Content(items, ".claude/settings.json");
            StringAssert.Contains(settings, "Bash(git push origin master*)");
            StringAssert.Contains(settings, "PowerShell(git push origin develop*)");

            foreach (var item in items.Where(item => item.RelativePath.StartsWith(".claude/", StringComparison.Ordinal) || item.RelativePath == "docs/standard/WORKFLOW_AGENTI.md"))
            {
                Assert.IsFalse(item.Content!.Contains("staging", StringComparison.Ordinal), item.RelativePath);
            }
        }

        [DataTestMethod]
        [DataRow((int)BackendLanguage.CSharp)]
        [DataRow((int)BackendLanguage.Python)]
        public void Plan_SettingsIsValidJsonWithBothHooks(int backendValue)
        {
            var items = Plan(Options((BackendLanguage)backendValue, NaturalLanguage.Italian) with { ProductionBranch = "release-1.0" });

            using var document = JsonDocument.Parse(Content(items, ".claude/settings.json"));
            var hooks = document.RootElement.GetProperty("hooks").GetProperty("PreToolUse");

            Assert.AreEqual(2, hooks.GetArrayLength());
            Assert.IsTrue(document.RootElement.GetProperty("permissions").GetProperty("deny").GetArrayLength() > 0);
            Assert.IsFalse(Content(items, ".claude/settings.json").Contains("enabledPlugins", StringComparison.Ordinal));
        }

        [TestMethod]
        public void Plan_HasNoTraceOfTheOriginProject()
        {
            foreach (var documentation in Enum.GetValues<NaturalLanguage>())
            foreach (var backend in new[] { BackendLanguage.CSharp, BackendLanguage.Php })
            {
                var workflowItems = Plan(Options(backend, documentation))
                    .Where(item => item.RelativePath.StartsWith(".claude/", StringComparison.Ordinal)
                        || item.RelativePath is "docs/standard/WORKFLOW_AGENTI.md" or ".github/pull_request_template.md");

                foreach (var item in workflowItems)
                {
                    foreach (var forbidden in new[] { "LaRadura", "laradura", "euris", "gw.ai" })
                    {
                        Assert.IsFalse(item.Content!.Contains(forbidden, StringComparison.Ordinal), $"{item.RelativePath}: {forbidden}");
                    }
                }
            }
        }

        [TestMethod]
        public void Plan_VerifierRunsTheProfileCommands()
        {
            var dotNet = Content(Plan(Options(BackendLanguage.CSharp, NaturalLanguage.Italian)), ".claude/agents/shop-verifier.md");
            StringAssert.Contains(dotNet, "dotnet build src/Shop.sln");
            StringAssert.Contains(dotNet, "dotnet format src/Shop.sln --verify-no-changes");

            var python = Content(Plan(Options(BackendLanguage.Python, NaturalLanguage.English)), ".claude/agents/shop-verifier.md");
            StringAssert.Contains(python, "ruff format --check");

            var template = Content(Plan(Options(BackendLanguage.CSharp, NaturalLanguage.Italian)), ".github/pull_request_template.md");
            StringAssert.Contains(template, "dotnet test src/Shop.sln");
        }

        [DataTestMethod]
        [DataRow("Shop", "shop")]
        [DataRow("Acme.Shop", "acme-shop")]
        [DataRow("MyShop2", "myshop2")]
        [DataRow("Acme..Shop.", "acme-shop")]
        public void BuildSlug_ProducesLowercaseWordsSeparatedByHyphens(string projectName, string expected)
        {
            Assert.AreEqual(expected, WorkflowPlan.BuildSlug(projectName));
        }

        [DataTestMethod]
        [DataRow("main", true)]
        [DataRow("release/1.0", true)]
        [DataRow("feature_x-2", true)]
        [DataRow("", false)]
        [DataRow("-bad", false)]
        [DataRow("a b", false)]
        [DataRow("a..b", false)]
        [DataRow("a\"b", false)]
        [DataRow("a'b", false)]
        [DataRow("a\\b", false)]
        [DataRow("branch/", false)]
        [DataRow("branch.lock", false)]
        public void BranchNames_AreValidatedBeforeBeingWrittenIntoScripts(string value, bool expected)
        {
            Assert.AreEqual(expected, WorkflowValidator.TryValidateBranchName(value, out _));
        }

        [DataTestMethod]
        [DataRow("sonnet", true)]
        [DataRow("claude-haiku-5-5", true)]
        [DataRow("claude-router-abc[1m]", true)]
        [DataRow("", false)]
        [DataRow("two words", false)]
        [DataRow("a\"b", false)]
        [DataRow("a\nb", false)]
        [DataRow("a: b", false)]
        public void ModelNames_AreValidatedBeforeBeingWrittenIntoFrontMatter(string value, bool expected)
        {
            Assert.AreEqual(expected, WorkflowValidator.TryValidateModelName(value, out _));
        }

        private static string Content(IReadOnlyList<GeneratedItem> items, string path)
            => items.Single(item => item.RelativePath == path).Content!;

        private static IReadOnlyList<GeneratedItem> Plan(GenerationOptions options)
            => StructureProfileFactory.Create(options.Profile, _templates).Plan(options);

        private static GenerationOptions Options(BackendLanguage backend, NaturalLanguage documentation) => new()
        {
            ProjectName = "Shop",
            OutputDirectory = Path.GetTempPath(),
            Backend = backend,
            AiDocumentationLanguage = documentation,
            Components = new[] { "Billing" }
        };
    }
}
