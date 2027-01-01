using System.Reflection;

namespace ExplicitArchitectureStructureCreator.Templates
{
    /// <summary>
    /// Reads the templates embedded from Templates/Resources. Names are relative paths without the ".tpl" extension,
    /// e.g. "Common/CLAUDE.md" or "DotNet/Core/Core.csproj".
    /// </summary>
    internal sealed class TemplateRepository
    {
        private const string PREFIX = "Templates/";
        private const string EXTENSION = ".tpl";

        private readonly Assembly _assembly;
        private readonly Dictionary<string, string> _resourceNames;

        public TemplateRepository()
            : this(typeof(TemplateRepository).Assembly)
        { }

        public TemplateRepository(Assembly assembly)
        {
            _assembly = assembly;
            _resourceNames = assembly
                .GetManifestResourceNames()
                .Where(name => name.StartsWith(PREFIX, StringComparison.Ordinal) && name.EndsWith(EXTENSION, StringComparison.Ordinal))
                .ToDictionary(
                    name => name[PREFIX.Length..^EXTENSION.Length].Replace('\\', '/'),
                    name => name,
                    StringComparer.OrdinalIgnoreCase);
        }

        public IEnumerable<string> TemplateNames => _resourceNames.Keys;

        public string Get(string templateName)
        {
            if (!_resourceNames.TryGetValue(templateName, out var resourceName))
            {
                throw new InvalidOperationException($"Template '{templateName}' not found among the embedded resources.");
            }

            using var stream = _assembly.GetManifestResourceStream(resourceName)!;
            using var reader = new StreamReader(stream);

            return reader.ReadToEnd();
        }
    }
}
