using System.Text.RegularExpressions;

namespace ExplicitArchitectureStructureCreator.Model
{
    internal static class NameValidator
    {
        private const string COMPONENT_SUFFIX = "Component";

        private static readonly Regex _projectNameRegex = new(@"^[A-Z][A-Za-z0-9]*(\.[A-Z][A-Za-z0-9]*)*$", RegexOptions.Compiled);
        private static readonly Regex _componentNameRegex = new(@"^[A-Z][A-Za-z0-9]*$", RegexOptions.Compiled);

        private static readonly string[] _reservedComponentNames = { "Component", "Shared", "SharedKernel", "Port", "Core", "Infrastructure", "Application", "Domain" };

        public static bool TryValidateProjectName(string? value, out string projectName, out string error)
        {
            projectName = value?.Trim() ?? string.Empty;
            error = string.Empty;

            if (projectName.Length == 0)
            {
                error = "The project name is required.";
                return false;
            }

            if (!_projectNameRegex.IsMatch(projectName))
            {
                error = $"'{projectName}' is not valid: use PascalCase letters and digits, optionally separated by dots (e.g. 'Shop' or 'Acme.Shop').";
                return false;
            }

            return true;
        }

        /// <summary>
        /// Accepts "Billing" or "BillingComponent" and always returns the bare name ("Billing").
        /// </summary>
        public static bool TryNormalizeComponentName(string? value, out string componentName, out string error)
        {
            componentName = value?.Trim() ?? string.Empty;
            error = string.Empty;

            if (componentName.EndsWith(COMPONENT_SUFFIX, StringComparison.Ordinal) && componentName.Length > COMPONENT_SUFFIX.Length)
            {
                componentName = componentName[..^COMPONENT_SUFFIX.Length];
            }

            if (!_componentNameRegex.IsMatch(componentName))
            {
                error = $"'{value}' is not a valid component name: use a single PascalCase word of letters and digits (e.g. 'Billing').";
                return false;
            }

            if (_reservedComponentNames.Contains(componentName, StringComparer.OrdinalIgnoreCase))
            {
                error = $"'{componentName}' is a reserved architectural name and cannot be used as a component.";
                return false;
            }

            return true;
        }

        /// <summary>
        /// Parses a comma separated list, normalizes every name and removes duplicates.
        /// </summary>
        public static bool TryParseComponentList(string? value, out IReadOnlyList<string> components, out IReadOnlyList<string> errors)
        {
            var result = new List<string>();
            var errorList = new List<string>();

            foreach (var rawName in (value ?? string.Empty).Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries))
            {
                if (TryNormalizeComponentName(rawName, out var componentName, out var error))
                {
                    if (!result.Contains(componentName, StringComparer.OrdinalIgnoreCase))
                    {
                        result.Add(componentName);
                    }
                }
                else
                {
                    errorList.Add(error);
                }
            }

            components = result;
            errors = errorList;

            return errorList.Count == 0;
        }
    }
}
