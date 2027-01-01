using ExplicitArchitectureStructureCreator.Cli;
using ExplicitArchitectureStructureCreator.Model;

namespace ExplicitArchitectureStructureCreator.Tests.Cli
{
    [TestClass]
    public sealed class InteractiveWizardTest
    {
        [TestMethod]
        public void Complete_WithInvalidAnswers_AsksAgainUntilValid()
        {
            var answers = string.Join(Environment.NewLine, "", "shop", "Shop", "C:/out", "x", "1", "0", "invalid", "it", "en", "it", "bad-name", "Billing", "desktop", "cli", "maybe", "n", "maybe", "y", "bad branch", "production", "integration", "opus", "bad model", "sonnet", "", "", "", "", "", "");
            var wizard = new InteractiveWizard(new StringReader(answers), new StringWriter());

            var options = wizard.Complete(new ParsedArguments());

            Assert.IsNotNull(options);
            Assert.AreEqual("Shop", options.ProjectName);
            Assert.AreEqual(ProfileKind.DotNet, options.Profile);
            CollectionAssert.AreEqual(new[] { "Billing" }, options.Components.ToArray());
            CollectionAssert.AreEqual(new[] { UserInterfaceKind.Cli }, options.UserInterfaces.ToArray());
            Assert.IsFalse(options.IncludeSample);
            Assert.AreEqual(NaturalLanguage.Italian, options.CommentsLanguage);
            Assert.AreEqual(NaturalLanguage.English, options.CodeLanguage);
            Assert.AreEqual(NaturalLanguage.Italian, options.AiDocumentationLanguage);
            Assert.IsTrue(options.IncludeWorkflow);
            Assert.AreEqual("production", options.ProductionBranch);
            Assert.AreEqual("integration", options.IntegrationBranch);
            Assert.AreEqual("opus", options.AgentModels[WorkflowAgentRole.Planner]);
            Assert.AreEqual("sonnet", options.AgentModels[WorkflowAgentRole.Architect]);
            Assert.AreEqual("haiku", options.AgentModels[WorkflowAgentRole.GitPublisher]);
        }

        [TestMethod]
        public void Complete_WhenWorkflowIsDeclined_AsksNoBranchOrModel()
        {
            var output = new StringWriter();

            var options = new InteractiveWizard(new StringReader("n"), output).Complete(ArgumentsWithoutWorkflowChoice());

            Assert.IsNotNull(options);
            Assert.IsFalse(options.IncludeWorkflow);
            Assert.IsFalse(output.ToString().Contains("Model of", StringComparison.Ordinal));
            Assert.IsFalse(output.ToString().Contains("branch (", StringComparison.Ordinal));
        }

        [TestMethod]
        public void Complete_WithEmptyAnswers_UsesTheDefaultBranchesAndModels()
        {
            var answers = string.Join(Environment.NewLine, Enumerable.Repeat(string.Empty, 11));

            var options = new InteractiveWizard(new StringReader(answers), new StringWriter()).Complete(ArgumentsWithoutWorkflowChoice());

            Assert.IsNotNull(options);
            Assert.IsTrue(options.IncludeWorkflow);
            Assert.AreEqual("main", options.ProductionBranch);
            Assert.AreEqual("staging", options.IntegrationBranch);
            foreach (var role in WorkflowDefaults.Roles)
            {
                Assert.AreEqual(WorkflowDefaults.DefaultModel(role), options.AgentModels[role]);
            }
        }

        [TestMethod]
        public void Complete_WithModelsFromArguments_AsksOnlyForTheMissingOnes()
        {
            var arguments = ArgumentsWithoutWorkflowChoice();
            arguments.IncludeWorkflow = true;
            arguments.ProductionBranch = "master";
            arguments.IntegrationBranch = "develop";
            foreach (var role in WorkflowDefaults.Roles.Where(role => role != WorkflowAgentRole.Verifier))
            {
                arguments.AgentModels[role] = "custom-" + WorkflowDefaults.CommandLineName(role);
            }

            var options = new InteractiveWizard(new StringReader("fast-model"), new StringWriter()).Complete(arguments);

            Assert.IsNotNull(options);
            Assert.AreEqual("fast-model", options.AgentModels[WorkflowAgentRole.Verifier]);
            Assert.AreEqual("custom-doc-writer", options.AgentModels[WorkflowAgentRole.DocWriter]);
            Assert.AreEqual("master", options.ProductionBranch);
        }

        [TestMethod]
        public void Complete_ClosedInputAtModelQuestion_ReturnsNull()
        {
            var answers = string.Join(Environment.NewLine, "y", "main", "staging", "opus");

            Assert.IsNull(new InteractiveWizard(new StringReader(answers), new StringWriter()).Complete(ArgumentsWithoutWorkflowChoice()));
        }

        [TestMethod]
        public void FromArgumentsOnly_UsesWorkflowDefaultsAndGivenModels()
        {
            var arguments = new ParsedArguments { ProjectName = "Shop" };
            arguments.AgentModels[WorkflowAgentRole.Reviewer] = "opus";

            var options = InteractiveWizard.FromArgumentsOnly(arguments, new StringWriter());

            Assert.IsNotNull(options);
            Assert.IsTrue(options.IncludeWorkflow);
            Assert.AreEqual("opus", options.AgentModels[WorkflowAgentRole.Reviewer]);
            Assert.AreEqual("sonnet", options.AgentModels[WorkflowAgentRole.Planner]);
            Assert.AreEqual("haiku", options.AgentModels[WorkflowAgentRole.Verifier]);
        }

        [TestMethod]
        public void Complete_WithValuesFromArguments_AsksNothing()
        {
            var wizard = new InteractiveWizard(new StringReader(string.Empty), new StringWriter());

            var options = wizard.Complete(new ParsedArguments
            {
                ProjectName = "Shop",
                OutputDirectory = "C:/out",
                Backend = BackendLanguage.Php,
                Frontend = FrontendKind.None,
                CommentsLanguage = NaturalLanguage.Italian,
                CodeLanguage = NaturalLanguage.English,
                AiDocumentationLanguage = NaturalLanguage.English,
                Components = new[] { "Billing" },
                IncludeWorkflow = false
            });

            Assert.IsNotNull(options);
            Assert.AreEqual(ProfileKind.Agnostic, options.Profile);
        }

        [TestMethod]
        public void Complete_WhenInputIsClosed_ReturnsNull()
        {
            var wizard = new InteractiveWizard(new StringReader(string.Empty), new StringWriter());

            Assert.IsNull(wizard.Complete(new ParsedArguments()));
        }

        [TestMethod]
        public void FromArgumentsOnly_UsesCompatibleLanguageDefaults()
        {
            var options = InteractiveWizard.FromArgumentsOnly(new ParsedArguments { ProjectName = "Shop" }, new StringWriter());
            Assert.IsNotNull(options);
            Assert.AreEqual(NaturalLanguage.English, options.CodeLanguage);
            Assert.AreEqual(NaturalLanguage.English, options.CommentsLanguage);
            Assert.AreEqual(NaturalLanguage.Italian, options.AiDocumentationLanguage);
        }

        [TestMethod]
        public void Complete_ClosedInputAtLanguageQuestion_ReturnsNull()
        {
            var arguments = new ParsedArguments { ProjectName = "Shop", OutputDirectory = "C:/out", Backend = BackendLanguage.CSharp, Frontend = FrontendKind.None };
            Assert.IsNull(new InteractiveWizard(new StringReader(string.Empty), new StringWriter()).Complete(arguments));
        }

        [TestMethod]
        public void FromArgumentsOnly_WithoutName_ReturnsNull()
        {
            Assert.IsNull(InteractiveWizard.FromArgumentsOnly(new ParsedArguments(), new StringWriter()));
        }

        private static ParsedArguments ArgumentsWithoutWorkflowChoice() => new()
        {
            ProjectName = "Shop",
            OutputDirectory = "C:/out",
            Backend = BackendLanguage.Php,
            Frontend = FrontendKind.None,
            CommentsLanguage = NaturalLanguage.English,
            CodeLanguage = NaturalLanguage.English,
            AiDocumentationLanguage = NaturalLanguage.Italian,
            Components = Array.Empty<string>()
        };
    }
}
