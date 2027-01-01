using ExplicitArchitectureStructureCreator.Model;
using ExplicitArchitectureStructureCreator.Templates;
using ExplicitArchitectureStructureCreator.Templates.Localization;

namespace ExplicitArchitectureStructureCreator.Generation
{
    internal static class LocalizationValues
    {
        public static Dictionary<string, string> Build(GenerationOptions options)
        {
            var values = CodeNames.GetValues(options.CodeLanguage);
            values["ProjectName"] = options.ProjectName;
            foreach (var (key, value) in CommentCatalog.GetValues(options.CommentsLanguage))
            {
                values[key] = TemplateRenderer.Render(value, values);
            }

            foreach (var (key, value) in MessageCatalog.GetValues(options.CodeLanguage))
            {
                values[key] = TemplateRenderer.Render(value, values);
            }

            var italianDocumentation = options.AiDocumentationLanguage == NaturalLanguage.Italian;
            string LanguageName(NaturalLanguage language) => (language, italianDocumentation) switch
            {
                (NaturalLanguage.Italian, true) => "italiano",
                (NaturalLanguage.Italian, false) => "Italian",
                (NaturalLanguage.English, true) => "inglese",
                (NaturalLanguage.English, false) => "English",
                _ => throw new ArgumentOutOfRangeException(nameof(language))
            };

            values["EnforcementLayersName"] = options.CodeLanguage == NaturalLanguage.Italian ? "Strati" : "Layers";
            values["EnforcementComponentsName"] = options.CodeLanguage == NaturalLanguage.Italian ? "Componenti" : "Components";
            values["CodeLanguage"] = LanguageName(options.CodeLanguage);
            values["CommentsLanguage"] = LanguageName(options.CommentsLanguage);
            values["AiDocumentationLanguage"] = LanguageName(options.AiDocumentationLanguage);
            values["SampleName"] = values["Code_Note"];
            values["CreateSampleName"] = values["Code_CreateNote"];
            values["GetSampleName"] = values["Code_GetNote"];
            values["SampleCreatedName"] = values["Code_NoteCreated"];
            values["SampleCreateMethodName"] = values["Code_Create"];
            values["SampleIdentifierName"] = values["Code_NoteIdentifier"];
            values["SampleNotifierPortName"] = "I" + values["Code_Notifier"];
            values["SampleClockPortName"] = "I" + values["Code_Clock"];
            values["SampleClockAdapterName"] = values["Code_SystemClock"] + "Adapter";
            var templates = new TemplateRepository();
            values["ApplicationCodeExample"] = TemplateRenderer.Render(templates.Get("DotNet/Sample/Application/CreateNoteCommandHandler.cs"), values);
            return values;
        }
    }
}
