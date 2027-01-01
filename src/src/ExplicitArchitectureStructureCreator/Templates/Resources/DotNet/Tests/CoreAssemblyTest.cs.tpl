namespace {{ProjectName}}.Core.Tests
{
    /// <summary>
    /// {{Comment_CoreAssemblyTest}}
    /// </summary>
    [TestClass]
    public sealed class CoreAssemblyTest
    {
        [TestMethod]
        public void {{Code_CoreAssemblyIsLoadable}}()
        {
            Assert.IsNotNull(CoreAssembly.Assembly);
        }
    }
}
