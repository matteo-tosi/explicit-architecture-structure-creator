namespace ExplicitArchitectureStructureCreator.Generation
{
    internal static class CommonPlan
    {
        /// <summary>
        /// Claude Code project commands generated in .claude/commands (template name = command name).
        /// </summary>
        public static readonly IReadOnlyList<string> SlashCommands = new[]
        {
            "nuovo-componente",
            "nuovo-caso-uso",
            "nuova-porta",
            "nuovo-evento",
            "verifica-architettura",
            "aggiorna-documentazione"
        };
    }

    /// <summary>
    /// NuGet versions written in the generated .csproj files. All of them support net8.0.
    /// </summary>
    internal static class PackageVersions
    {
        public const string DI_ABSTRACTIONS = "8.0.2";
        public const string DI = "8.0.1";
        public const string LOGGING_ABSTRACTIONS = "8.0.3";
        public const string LOGGING_CONSOLE = "8.0.1";
        public const string SWASHBUCKLE = "6.6.2";
        public const string TEST_SDK = "17.12.0";
        public const string MSTEST = "3.6.4";
        public const string COVERLET = "6.0.0";
        public const string NET_ARCH_TEST = "1.3.2";
        public const string MEDIATR = "12.4.0";
        public const string ENTITY_FRAMEWORK_CORE = "8.0.7";
        public const string SCRUTOR = "4.2.2";
    }
}
