using ExplicitArchitectureStructureCreator.Generation;
using ExplicitArchitectureStructureCreator.Model;
using ExplicitArchitectureStructureCreator.Templates;
using ExplicitArchitectureStructureCreator.Templates.Localization;

namespace ExplicitArchitectureStructureCreator.Tests.Generation
{
    [TestClass]
    public sealed class LocalizationTest
    {
        private static IEnumerable<object[]> Combinations()
        {
            foreach (var comments in Enum.GetValues<NaturalLanguage>())
            foreach (var code in Enum.GetValues<NaturalLanguage>())
            foreach (var documentation in Enum.GetValues<NaturalLanguage>())
            {
                yield return new object[] { (int)comments, (int)code, (int)documentation };
            }
        }

        [DataTestMethod]
        [DynamicData(nameof(Combinations), DynamicDataSourceType.Method)]
        public void DotNet_AllLanguageCombinations_AreIndependentAndComplete(int commentsValue, int codeValue, int documentationValue)
        {
            var comments = (NaturalLanguage)commentsValue;
            var code = (NaturalLanguage)codeValue;
            var documentation = (NaturalLanguage)documentationValue;
            var options = Options(comments, code, documentation);
            var items = new DotNetProfile(new TemplateRepository()).Plan(options);
            Assert.AreEqual(items.Count, items.Select(item => item.RelativePath).Distinct(StringComparer.OrdinalIgnoreCase).Count());
            Assert.IsFalse(items.Any(item => item.Content?.Contains("{{", StringComparison.Ordinal) == true));
            var sampleName = code == NaturalLanguage.Italian ? "Nota" : "Note";
            var source = items.Single(item => item.RelativePath.EndsWith($"/{sampleName}.cs", StringComparison.Ordinal)).Content!;
            StringAssert.Contains(source, "class " + sampleName);
            StringAssert.Contains(source, code == NaturalLanguage.Italian ? "Titolo" : "Title");
            var commentsValues = CommentCatalog.GetValues(comments);
            var sourceComment = commentsValues.First(pair => pair.Value.Contains("aggregate", StringComparison.OrdinalIgnoreCase) || pair.Value.Contains("aggregato", StringComparison.OrdinalIgnoreCase));
            var expectedComment = TemplateRenderer.Render(sourceComment.Value, CodeNames.GetValues(code));
            Assert.IsTrue(items.Any(item => item.Content?.Contains(expectedComment, StringComparison.Ordinal) == true));
            var policy = items.Single(item => item.RelativePath == "docs/standard/LINGUA_CODICE_E_DOCUMENTAZIONE.md").Content!;
            StringAssert.Contains(policy, documentation == NaturalLanguage.Italian ? "Lingua" : "Language");
            var values = LocalizationValues.Build(options);
            StringAssert.Contains(policy, values["CodeLanguage"]);
            StringAssert.Contains(policy, values["CommentsLanguage"]);
            StringAssert.Contains(policy, values["AiDocumentationLanguage"]);
            StringAssert.Contains(policy, documentation == NaturalLanguage.Italian ? "parole intere" : "whole words");
            var naming = items.Single(item => item.RelativePath == "docs/architettura/CONVENZIONI_NAMING.md").Content!;
            StringAssert.Contains(naming, documentation == NaturalLanguage.Italian ? "abbreviazioni" : "abbreviations");
            var commands = items.Where(item => item.RelativePath.StartsWith(".claude/commands/", StringComparison.Ordinal));
            Assert.IsTrue(commands.All(item => item.Content!.Contains(documentation == NaturalLanguage.Italian ? "abbreviazioni" : "abbreviations", StringComparison.Ordinal)));
        }

        [TestMethod]
        public void MarkdownTranslations_CoverEveryOriginalTemplate()
        {
            var repository = new TemplateRepository();
            foreach (var template in repository.TemplateNames.Where(name => name.EndsWith(".md", StringComparison.Ordinal) && !name.StartsWith("English/", StringComparison.Ordinal)))
            {
                Assert.IsTrue(repository.TemplateNames.Contains("English/" + template), template);
            }
        }

        [TestMethod]
        public void Agnostic_AllBackendsAndFrontends_RenderInBothDocumentationLanguages()
        {
            foreach (var backend in new[] { BackendLanguage.Php, BackendLanguage.Python, BackendLanguage.Java })
            foreach (var frontend in Enum.GetValues<FrontendKind>())
            foreach (var combination in Combinations())
            {
                var options = Options((NaturalLanguage)(int)combination[0], (NaturalLanguage)(int)combination[1], (NaturalLanguage)(int)combination[2]) with { Backend = backend, Frontend = frontend };
                var items = new AgnosticProfile(new TemplateRepository()).Plan(options);
                Assert.IsFalse(items.Any(item => item.Content?.Contains("{{", StringComparison.Ordinal) == true), $"{backend}/{frontend}");
                Assert.IsFalse(items.Any(item => item.RelativePath.EndsWith(".cs", StringComparison.Ordinal)));
            }
        }

        [TestMethod]
        public void SampleAndUserComponentNames_AreNotConfused()
        {
            var options = Options(NaturalLanguage.Italian, NaturalLanguage.Italian, NaturalLanguage.English) with { Components = new[] { "Note", "Nota", "Billing" } };
            var items = new DotNetProfile(new TemplateRepository()).Plan(options);
            Assert.AreEqual(1, items.Count(item => item.RelativePath == "src/Shop.Core/Component/NotaComponent/CLAUDE.md"));
            Assert.IsTrue(items.Any(item => item.RelativePath == "src/Shop.Core/Component/NoteComponent/CLAUDE.md"));
            Assert.IsTrue(items.Any(item => item.RelativePath == "src/Shop.Core/Component/BillingComponent/CLAUDE.md"));
            var withoutSample = new DotNetProfile(new TemplateRepository()).Plan(options with { IncludeSample = false, Components = new[] { "Billing" } });
            Assert.IsFalse(withoutSample.Any(item => item.RelativePath.Contains("NotaComponent", StringComparison.Ordinal)));
        }

        [TestMethod]
        public void CodeCatalog_UsesWholeWordsInOwnedIdentifiers()
        {
            foreach (var language in Enum.GetValues<NaturalLanguage>())
            {
                foreach (var value in CodeNames.GetValues(language).Where(pair => !pair.Key.EndsWith("Route", StringComparison.Ordinal) && !pair.Key.EndsWith("Verb", StringComparison.Ordinal)).Select(pair => pair.Value))
                {
                    Assert.IsFalse(new[] { "id", "repo", "config", "msg", "i", "x" }.Contains(value, StringComparer.OrdinalIgnoreCase), value);
                    Assert.IsFalse(value.Contains("Utc", StringComparison.Ordinal), value);
                }
            }
        }

        private static GenerationOptions Options(NaturalLanguage comments, NaturalLanguage code, NaturalLanguage documentation) => new()
        {
            ProjectName = "Shop",
            OutputDirectory = Path.GetTempPath(),
            CommentsLanguage = comments,
            CodeLanguage = code,
            AiDocumentationLanguage = documentation,
            Components = new[] { "Billing" },
            UserInterfaces = new[] { UserInterfaceKind.WebApi, UserInterfaceKind.Cli }
        };
    }
}
