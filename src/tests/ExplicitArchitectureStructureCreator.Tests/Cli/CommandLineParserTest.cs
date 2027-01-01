using ExplicitArchitectureStructureCreator.Cli;
using ExplicitArchitectureStructureCreator.Model;

namespace ExplicitArchitectureStructureCreator.Tests.Cli
{
    [TestClass]
    public sealed class CommandLineParserTest
    {
        [TestMethod]
        public void Parse_WithAllOptions_FillsEveryValue()
        {
            var result = CommandLineParser.Parse(new[]
            {
                "--name", "Shop", "-o", "C:/out", "-b", "php", "-c", "Billing,Catalog", "-u", "webapi,cli", "--no-sample", "--dry-run", "-y"
            });

            Assert.AreEqual(0, result.Errors.Count);
            Assert.AreEqual("Shop", result.ProjectName);
            Assert.AreEqual("C:/out", result.OutputDirectory);
            Assert.AreEqual(BackendLanguage.Php, result.Backend);
            CollectionAssert.AreEqual(new[] { "Billing", "Catalog" }, result.Components!.ToArray());
            CollectionAssert.AreEqual(new[] { UserInterfaceKind.WebApi, UserInterfaceKind.Cli }, result.UserInterfaces!.ToArray());
            Assert.IsFalse(result.IncludeSample);
            Assert.IsTrue(result.DryRun);
            Assert.IsTrue(result.NonInteractive);
        }

        [TestMethod]
        public void Parse_WithoutArguments_LeavesValuesToTheWizard()
        {
            var result = CommandLineParser.Parse(Array.Empty<string>());

            Assert.AreEqual(0, result.Errors.Count);
            Assert.IsNull(result.ProjectName);
            Assert.IsNull(result.Backend);
            Assert.IsNull(result.CommentsLanguage);
            Assert.IsNull(result.CodeLanguage);
            Assert.IsNull(result.AiDocumentationLanguage);
            Assert.IsNull(result.IncludeSample);
        }

        [DataTestMethod]
        [DataRow("--profile", "java")]
        [DataRow("--ui", "desktop")]
        [DataRow("--components", "bad-name")]
        [DataRow("--unknown", "x")]
        public void Parse_WithInvalidValue_ReportsError(string option, string value)
        {
            var result = CommandLineParser.Parse(new[] { option, value });

            Assert.IsTrue(result.Errors.Count > 0);
        }

        [TestMethod]
        public void Parse_LanguagesAreIndependent()
        {
            var result = CommandLineParser.Parse(new[] { "--comments-language", "italian", "--code-language", "EN", "--ai-docs-language", "english" });
            Assert.AreEqual(0, result.Errors.Count);
            Assert.AreEqual(NaturalLanguage.Italian, result.CommentsLanguage);
            Assert.AreEqual(NaturalLanguage.English, result.CodeLanguage);
            Assert.AreEqual(NaturalLanguage.English, result.AiDocumentationLanguage);
        }

        [DataTestMethod]
        [DataRow("--comments-language")]
        [DataRow("--code-language")]
        [DataRow("--ai-docs-language")]
        public void Parse_InvalidOrMissingLanguage_ReportsError(string option)
        {
            Assert.IsTrue(CommandLineParser.Parse(new[] { option, "fr" }).Errors.Count > 0);
            Assert.IsTrue(CommandLineParser.Parse(new[] { option }).Errors.Count > 0);
        }

        [TestMethod]
        public void Parse_WithMissingValue_ReportsError()
        {
            var result = CommandLineParser.Parse(new[] { "--name", "--dry-run" });

            Assert.IsTrue(result.Errors.Any(e => e.Contains("--name")));
            Assert.IsTrue(result.DryRun);
        }

        [TestMethod]
        public void Parse_WorkflowOptions_FillsBranchesAndModels()
        {
            var result = CommandLineParser.Parse(new[]
            {
                "--production-branch", "master", "--integration-branch", "develop",
                "--model-planner", "opus", "--model-doc-writer", "claude-haiku-5-5", "--model-git-publisher", "inherit"
            });

            Assert.AreEqual(0, result.Errors.Count);
            Assert.AreEqual("master", result.ProductionBranch);
            Assert.AreEqual("develop", result.IntegrationBranch);
            Assert.AreEqual("opus", result.AgentModels[WorkflowAgentRole.Planner]);
            Assert.AreEqual("claude-haiku-5-5", result.AgentModels[WorkflowAgentRole.DocWriter]);
            Assert.AreEqual("inherit", result.AgentModels[WorkflowAgentRole.GitPublisher]);
            Assert.IsNull(result.IncludeWorkflow);
        }

        [TestMethod]
        public void Parse_NoWorkflow_DisablesIt()
        {
            Assert.AreEqual(false, CommandLineParser.Parse(new[] { "--no-workflow" }).IncludeWorkflow);
        }

        [DataTestMethod]
        [DataRow("--model-unknown", "opus")]
        [DataRow("--model-planner", "two words")]
        [DataRow("--model-planner", "bad\"quote")]
        [DataRow("--production-branch", "bad branch")]
        [DataRow("--integration-branch", "..")]
        [DataRow("--integration-branch", "a\"b")]
        public void Parse_InvalidWorkflowValues_ReportErrors(string option, string value)
        {
            var result = CommandLineParser.Parse(new[] { option, value });

            Assert.AreNotEqual(0, result.Errors.Count);
        }
    }
}
