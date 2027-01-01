using ExplicitArchitectureStructureCreator.Model;

namespace ExplicitArchitectureStructureCreator.Tests.Model
{
    [TestClass]
    public sealed class NameValidatorTest
    {
        [DataTestMethod]
        [DataRow("Shop")]
        [DataRow("Acme.Shop")]
        [DataRow("Shop2")]
        public void TryValidateProjectName_WithPascalCase_IsValid(string name)
        {
            Assert.IsTrue(NameValidator.TryValidateProjectName(name, out var projectName, out _));
            Assert.AreEqual(name, projectName);
        }

        [DataTestMethod]
        [DataRow("")]
        [DataRow("shop")]
        [DataRow("9Shop")]
        [DataRow("My Shop")]
        [DataRow("Shop.")]
        [DataRow("My-Shop")]
        public void TryValidateProjectName_WithInvalidName_ReturnsError(string name)
        {
            Assert.IsFalse(NameValidator.TryValidateProjectName(name, out _, out var error));
            Assert.AreNotEqual(string.Empty, error);
        }

        [TestMethod]
        public void TryNormalizeComponentName_WithSuffix_RemovesIt()
        {
            Assert.IsTrue(NameValidator.TryNormalizeComponentName("BillingComponent", out var name, out _));
            Assert.AreEqual("Billing", name);
        }

        [DataTestMethod]
        [DataRow("SharedKernel")]
        [DataRow("port")]
        [DataRow("bad-name")]
        [DataRow("Component")]
        public void TryNormalizeComponentName_WithReservedOrInvalidName_ReturnsError(string value)
        {
            Assert.IsFalse(NameValidator.TryNormalizeComponentName(value, out _, out _));
        }

        [TestMethod]
        public void TryParseComponentList_RemovesDuplicatesAndBlanks()
        {
            Assert.IsTrue(NameValidator.TryParseComponentList(" Billing, ,BillingComponent,Catalog ", out var components, out _));
            CollectionAssert.AreEqual(new[] { "Billing", "Catalog" }, components.ToArray());
        }
    }
}
