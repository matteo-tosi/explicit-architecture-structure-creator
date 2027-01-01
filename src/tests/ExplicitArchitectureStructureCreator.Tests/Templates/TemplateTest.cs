using ExplicitArchitectureStructureCreator.Templates;

namespace ExplicitArchitectureStructureCreator.Tests.Templates
{
    [TestClass]
    public sealed class TemplateTest
    {
        [TestMethod]
        public void Render_ReplacesEveryPlaceholder()
        {
            var result = TemplateRenderer.Render("{{A}}-{{B}}-{{A}}", new Dictionary<string, string> { ["A"] = "x", ["B"] = "y" });

            Assert.AreEqual("x-y-x", result);
        }

        [TestMethod]
        public void Render_WithUnknownPlaceholder_Throws()
        {
            _ = Assert.ThrowsException<InvalidOperationException>(() => TemplateRenderer.Render("{{Missing}}", new Dictionary<string, string>()));
        }

        [TestMethod]
        public void Render_LeavesCSharpBracesUntouched()
        {
            const string CODE = "public sealed class A { public int B { get; } }";

            Assert.AreEqual(CODE, TemplateRenderer.Render(CODE, new Dictionary<string, string>()));
        }

        [TestMethod]
        public void Repository_ContainsTemplatesWhoseNameLooksLikeACulture()
        {
            // "Foo.cs.tpl" must not be compiled into a Czech satellite assembly.
            var repository = new TemplateRepository();

            Assert.IsTrue(repository.TemplateNames.Contains("DotNet/Lib/DomainAbstraction/Entity/AbstractEntity.cs"));
            Assert.IsTrue(repository.TemplateNames.Contains("Common/CLAUDE.md"));
        }
    }
}
