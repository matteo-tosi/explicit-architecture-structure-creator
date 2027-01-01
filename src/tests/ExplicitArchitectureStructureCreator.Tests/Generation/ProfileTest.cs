using ExplicitArchitectureStructureCreator.Generation;
using ExplicitArchitectureStructureCreator.Model;
using ExplicitArchitectureStructureCreator.Templates;

namespace ExplicitArchitectureStructureCreator.Tests.Generation
{
    [TestClass]
    public sealed class ProfileTest
    {
        private static readonly TemplateRepository _templates = new();

        [TestMethod]
        public void DotNetPlan_HasClaudeInstructionsInEveryArchitecturalFolder()
        {
            var paths = PlanPaths(ProfileKind.DotNet, components: new[] { "Billing" });

            foreach (var expected in new[]
            {
                "CLAUDE.md",
                "src/Shop.Core/CLAUDE.md",
                "src/Shop.Core/Component/CLAUDE.md",
                "src/Shop.Core/Component/BillingComponent/CLAUDE.md",
                "src/Shop.Core/Component/BillingComponent/Application/CLAUDE.md",
                "src/Shop.Core/Component/BillingComponent/Domain/CLAUDE.md",
                "src/Shop.Core/Port/CLAUDE.md",
                "src/Shop.Core/SharedKernel/CLAUDE.md",
                "src/Shop.Infrastructure/CLAUDE.md",
                "src/user-interface/CLAUDE.md",
                "tests/CLAUDE.md",
                "lib/DotNetExtensions/CLAUDE.md",
                ".claude/commands/nuovo-componente.md",
                "docs/adr/0001-scelte-architetturali.md"
            })
            {
                CollectionAssert.Contains(paths, expected);
            }
        }

        [TestMethod]
        public void DotNetPlan_WithoutSample_HasNoNoteComponent()
        {
            var paths = PlanPaths(ProfileKind.DotNet, includeSample: false);

            Assert.IsFalse(paths.Any(p => p.Contains("Note", StringComparison.Ordinal)));
        }

        [TestMethod]
        public void DotNetPlan_OnlyIncludesSelectedUserInterfaces()
        {
            var paths = PlanPaths(ProfileKind.DotNet, userInterfaces: new[] { UserInterfaceKind.Cli });
            var solution = Plan(ProfileKind.DotNet, userInterfaces: new[] { UserInterfaceKind.Cli }).Single(i => i.RelativePath == "src/Shop.sln").Content!;

            CollectionAssert.Contains(paths, "src/user-interface/Shop.Cli/Shop.Cli.csproj");
            Assert.IsFalse(paths.Any(p => p.Contains("Web.Api", StringComparison.Ordinal)));
            StringAssert.Contains(solution, "Shop.Cli.csproj");
            Assert.IsFalse(solution.Contains("Web.Api", StringComparison.Ordinal));
        }

        [DataTestMethod]
        [DataRow("DotNet")]
        [DataRow("Agnostic")]
        public void Plan_HasNoUnresolvedPlaceholderAndNoDuplicatePath(string profile)
        {
            var items = Plan(Enum.Parse<ProfileKind>(profile), components: new[] { "Billing", "Catalog" });

            Assert.AreEqual(items.Count, items.Select(i => i.RelativePath).Distinct(StringComparer.OrdinalIgnoreCase).Count());
            Assert.IsFalse(items.Any(i => i.Content?.Contains("{{", StringComparison.Ordinal) == true));
        }

        [TestMethod]
        public void AgnosticPlan_ContainsNoSourceCode()
        {
            var paths = PlanPaths(ProfileKind.Agnostic, components: new[] { "Billing" });

            Assert.IsFalse(paths.Any(path => path.EndsWith(".cs", StringComparison.Ordinal) || path.EndsWith(".csproj", StringComparison.Ordinal)));
            CollectionAssert.Contains(paths, ".php-cs-fixer.dist.php");
            CollectionAssert.Contains(paths, "src/Core/Component/BillingComponent/Domain/CLAUDE.md");
            CollectionAssert.Contains(paths, "docs/architettura/ENFORCEMENT.md");
        }

        [TestMethod]
        public void Writer_NeverOverwritesAndSupportsDryRun()
        {
            var root = Path.Combine(Path.GetTempPath(), "eas-tests-" + Guid.NewGuid().ToString("N"));
            var writer = new FileSystemWriter();
            var items = new[] { GeneratedItem.Folder("a"), GeneratedItem.File("a/b.md", "first") };

            try
            {
                var dryRun = writer.Write(root, items, dryRun: true);
                Assert.IsTrue(dryRun.All(r => r.Outcome == WriteOutcome.WouldCreate));
                Assert.IsFalse(Directory.Exists(root));

                var first = writer.Write(root, items, dryRun: false);
                Assert.IsTrue(first.All(r => r.Outcome == WriteOutcome.Created));

                var second = writer.Write(root, new[] { GeneratedItem.File("a/b.md", "second") }, dryRun: false);
                Assert.AreEqual(WriteOutcome.AlreadyExists, second.Single().Outcome);
                Assert.AreEqual("first", File.ReadAllText(Path.Combine(root, "a", "b.md")));
            }
            finally
            {
                if (Directory.Exists(root))
                {
                    Directory.Delete(root, recursive: true);
                }
            }
        }

        private static List<string> PlanPaths(
            ProfileKind profile,
            IReadOnlyList<string>? components = null,
            IReadOnlyList<UserInterfaceKind>? userInterfaces = null,
            bool includeSample = true)
            => Plan(profile, components, userInterfaces, includeSample).Select(i => i.RelativePath).ToList();

        private static IReadOnlyList<GeneratedItem> Plan(
            ProfileKind profile,
            IReadOnlyList<string>? components = null,
            IReadOnlyList<UserInterfaceKind>? userInterfaces = null,
            bool includeSample = true)
        {
            var options = new GenerationOptions
            {
                ProjectName = "Shop",
                OutputDirectory = Path.GetTempPath(),
                Backend = profile == ProfileKind.DotNet ? BackendLanguage.CSharp : BackendLanguage.Php,
                Components = components ?? Array.Empty<string>(),
                UserInterfaces = userInterfaces ?? new[] { UserInterfaceKind.WebApi, UserInterfaceKind.Cli },
                IncludeSample = includeSample
            };

            return StructureProfileFactory.Create(profile, _templates).Plan(options);
        }
    }
}
