using System.Text.RegularExpressions;

namespace ExplicitArchitectureStructureCreator.Templates
{
    /// <summary>
    /// Replaces {{Placeholder}} tokens. An unknown placeholder is an error, so a typo in a template never reaches the user.
    /// </summary>
    internal static class TemplateRenderer
    {
        private static readonly Regex _placeholderRegex = new(@"\{\{([A-Za-z][A-Za-z0-9_]*)\}\}", RegexOptions.Compiled);

        public static string Render(string template, IReadOnlyDictionary<string, string> values)
        {
            return _placeholderRegex.Replace(template, match =>
            {
                var key = match.Groups[1].Value;

                return values.TryGetValue(key, out var value)
                    ? value
                    : throw new InvalidOperationException($"Placeholder '{{{{{key}}}}}' has no value.");
            });
        }
    }
}
