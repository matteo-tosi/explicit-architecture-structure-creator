using System.Text;

namespace ExplicitArchitectureStructureCreator.Generation
{
    internal sealed record SolutionProject(string Name, string RelativePath, string SolutionFolder);

    /// <summary>
    /// Builds a classic Visual Studio .sln (readable by Visual Studio, Rider and the .NET 8 SDK) with fresh GUIDs.
    /// </summary>
    internal static class SolutionFileBuilder
    {
        private const string CSHARP_PROJECT_TYPE = "9A19103F-16F7-4668-BE54-9A1E7A4F7556";
        private const string SOLUTION_FOLDER_TYPE = "2150E333-8FDC-42A3-9474-1A3956D46DE8";

        public static string Build(IReadOnlyList<SolutionProject> projects)
        {
            var folders = projects
                .Select(p => p.SolutionFolder)
                .Distinct()
                .ToDictionary(folder => folder, _ => NewGuid());
            var projectGuids = projects.ToDictionary(p => p, _ => NewGuid());

            var builder = new StringBuilder();
            _ = builder.AppendLine();
            _ = builder.AppendLine("Microsoft Visual Studio Solution File, Format Version 12.00");
            _ = builder.AppendLine("# Visual Studio Version 17");
            _ = builder.AppendLine("VisualStudioVersion = 17.0.31903.59");
            _ = builder.AppendLine("MinimumVisualStudioVersion = 10.0.40219.1");

            foreach (var (folder, guid) in folders)
            {
                _ = builder.AppendLine($"Project(\"{{{SOLUTION_FOLDER_TYPE}}}\") = \"{folder}\", \"{folder}\", \"{{{guid}}}\"");
                _ = builder.AppendLine("EndProject");
            }

            foreach (var (project, guid) in projectGuids)
            {
                var path = project.RelativePath.Replace('/', '\\');
                _ = builder.AppendLine($"Project(\"{{{CSHARP_PROJECT_TYPE}}}\") = \"{project.Name}\", \"{path}\", \"{{{guid}}}\"");
                _ = builder.AppendLine("EndProject");
            }

            _ = builder.AppendLine("Global");
            _ = builder.AppendLine("\tGlobalSection(SolutionConfigurationPlatforms) = preSolution");
            _ = builder.AppendLine("\t\tDebug|Any CPU = Debug|Any CPU");
            _ = builder.AppendLine("\t\tRelease|Any CPU = Release|Any CPU");
            _ = builder.AppendLine("\tEndGlobalSection");
            _ = builder.AppendLine("\tGlobalSection(ProjectConfigurationPlatforms) = postSolution");

            foreach (var guid in projectGuids.Values)
            {
                foreach (var configuration in new[] { "Debug", "Release" })
                {
                    _ = builder.AppendLine($"\t\t{{{guid}}}.{configuration}|Any CPU.ActiveCfg = {configuration}|Any CPU");
                    _ = builder.AppendLine($"\t\t{{{guid}}}.{configuration}|Any CPU.Build.0 = {configuration}|Any CPU");
                }
            }

            _ = builder.AppendLine("\tEndGlobalSection");
            _ = builder.AppendLine("\tGlobalSection(SolutionProperties) = preSolution");
            _ = builder.AppendLine("\t\tHideSolutionNode = FALSE");
            _ = builder.AppendLine("\tEndGlobalSection");
            _ = builder.AppendLine("\tGlobalSection(NestedProjects) = preSolution");

            foreach (var (project, guid) in projectGuids)
            {
                _ = builder.AppendLine($"\t\t{{{guid}}} = {{{folders[project.SolutionFolder]}}}");
            }

            _ = builder.AppendLine("\tEndGlobalSection");
            _ = builder.AppendLine("\tGlobalSection(ExtensibilityGlobals) = postSolution");
            _ = builder.AppendLine($"\t\tSolutionGuid = {{{NewGuid()}}}");
            _ = builder.AppendLine("\tEndGlobalSection");
            _ = builder.AppendLine("EndGlobal");

            return builder.ToString();
        }

        private static string NewGuid() => Guid.NewGuid().ToString("D").ToUpperInvariant();
    }
}
