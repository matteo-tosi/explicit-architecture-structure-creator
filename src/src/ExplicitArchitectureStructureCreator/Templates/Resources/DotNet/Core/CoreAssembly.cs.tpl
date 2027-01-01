using System.Reflection;

namespace {{ProjectName}}.Core
{
    /// <summary>
    /// {{Comment_CoreAssembly}}
    /// </summary>
    public static class CoreAssembly
    {
        public static Assembly Assembly => typeof(CoreAssembly).Assembly;
    }
}
