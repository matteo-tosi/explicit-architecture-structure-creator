using System.Text.RegularExpressions;

namespace ExplicitArchitectureStructureCreator.Model
{
    /// <summary>
    /// Validates the values written into generated JSON, JavaScript and YAML front matter.
    /// </summary>
    internal static partial class WorkflowValidator
    {
        [GeneratedRegex(@"^[A-Za-z0-9][A-Za-z0-9._/\-]*$")]
        private static partial Regex BranchPattern();

        [GeneratedRegex(@"^[A-Za-z0-9][A-Za-z0-9._:/\[\]\-]*$")]
        private static partial Regex ModelPattern();

        public static bool TryValidateBranchName(string? value, out string error)
        {
            if (value == null || !BranchPattern().IsMatch(value) || value.EndsWith('/') || value.EndsWith(".lock", StringComparison.Ordinal) || value.Contains("..", StringComparison.Ordinal))
            {
                error = "A branch name uses letters, digits, '.', '_', '-' and '/', and starts with a letter or digit (e.g. main, staging).";
                return false;
            }

            error = string.Empty;
            return true;
        }

        public static bool TryValidateModelName(string? value, out string error)
        {
            if (value == null || !ModelPattern().IsMatch(value))
            {
                error = "A model name has no spaces and uses letters, digits and . _ : / [ ] - (e.g. sonnet, haiku, opus, inherit or a full model id).";
                return false;
            }

            error = string.Empty;
            return true;
        }
    }
}
