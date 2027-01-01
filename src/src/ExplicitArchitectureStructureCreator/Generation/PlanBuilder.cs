using ExplicitArchitectureStructureCreator.Templates;
using ExplicitArchitectureStructureCreator.Model;

namespace ExplicitArchitectureStructureCreator.Generation
{
    /// <summary>
    /// Collects the items of a profile. The first item planned for a path wins, so a profile can
    /// plan a specific file before the common one without producing duplicates.
    /// </summary>
    internal sealed class PlanBuilder
    {
        public const string STACK_NOTES = "StackNotes";

        private readonly TemplateRepository _templates;
        private readonly IReadOnlyDictionary<string, string> _values;
        private readonly string _profileFolder;
        private readonly NaturalLanguage _documentationLanguage;
        private readonly List<GeneratedItem> _items = new();
        private readonly HashSet<string> _paths = new(StringComparer.OrdinalIgnoreCase);

        public PlanBuilder(TemplateRepository templates, IReadOnlyDictionary<string, string> values, string profileFolder, NaturalLanguage documentationLanguage = NaturalLanguage.Italian)
        {
            _templates = templates;
            _values = values;
            _profileFolder = profileFolder;
            _documentationLanguage = documentationLanguage;
        }

        private string DocumentationTemplate(string templateName)
            => _documentationLanguage == NaturalLanguage.English && templateName.EndsWith(".md", StringComparison.Ordinal)
                ? $"English/{templateName}"
                : templateName;

        public IReadOnlyList<GeneratedItem> Items => _items;

        public PlanBuilder Folder(string relativePath)
        {
            this.Add(GeneratedItem.Folder(relativePath));
            return this;
        }

        public PlanBuilder Content(string relativePath, string content)
        {
            this.Add(GeneratedItem.File(relativePath, content));
            return this;
        }

        /// <summary>
        /// Renders a template. When <paramref name="notes"/> is given, the optional template
        /// "&lt;Profile&gt;/Notes/&lt;notes&gt;.md" is rendered and injected as {{StackNotes}}.
        /// </summary>
        public PlanBuilder File(
            string relativePath,
            string templateName,
            string? notes = null,
            IReadOnlyDictionary<string, string>? extraValues = null)
        {
            var values = this.Merge(extraValues);

            if (notes != null)
            {
                var originalNotesTemplate = $"{_profileFolder}/Notes/{notes}.md";
                values[STACK_NOTES] = _templates.TemplateNames.Contains(originalNotesTemplate, StringComparer.OrdinalIgnoreCase)
                    ? TemplateRenderer.Render(_templates.Get(DocumentationTemplate(originalNotesTemplate)), values).Trim()
                    : string.Empty;
            }

            this.Add(GeneratedItem.File(relativePath, TemplateRenderer.Render(_templates.Get(DocumentationTemplate(templateName)), values)));
            return this;
        }

        private Dictionary<string, string> Merge(IReadOnlyDictionary<string, string>? extraValues)
        {
            var values = new Dictionary<string, string>(_values);

            foreach (var (key, value) in extraValues ?? new Dictionary<string, string>())
            {
                values[key] = value;
            }

            return values;
        }

        private void Add(GeneratedItem item)
        {
            if (_paths.Add(item.RelativePath))
            {
                _items.Add(item);
            }
        }
    }
}
