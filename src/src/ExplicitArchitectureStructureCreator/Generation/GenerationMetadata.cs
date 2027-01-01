using System.Text.Json;
using System.Text.Json.Serialization;
using ExplicitArchitectureStructureCreator.Model;

namespace ExplicitArchitectureStructureCreator.Generation
{
    internal sealed record GenerationMetadata
    {
        public const string FILE_NAME = ".scaffolding.json";
        public required int SchemaVersion { get; init; }
        public required NaturalLanguage CommentsLanguage { get; init; }
        public required NaturalLanguage CodeLanguage { get; init; }
        public required NaturalLanguage AiDocumentationLanguage { get; init; }

        private static readonly JsonSerializerOptions _serializerOptions = new()
        {
            WriteIndented = true,
            Converters = { new JsonStringEnumConverter() }
        };

        public static GenerationMetadata FromOptions(GenerationOptions options) => new()
        {
            SchemaVersion = 1,
            CommentsLanguage = options.CommentsLanguage,
            CodeLanguage = options.CodeLanguage,
            AiDocumentationLanguage = options.AiDocumentationLanguage
        };

        public GeneratedItem ToGeneratedItem()
            => GeneratedItem.File(FILE_NAME, JsonSerializer.Serialize(this, _serializerOptions) + Environment.NewLine);

        public static void ValidateDestination(GenerationOptions options)
        {
            if (!Directory.Exists(options.ProjectDirectory))
            {
                return;
            }

            var metadataPath = Path.Combine(options.ProjectDirectory, FILE_NAME);
            if (!File.Exists(metadataPath))
            {
                if (Directory.EnumerateFileSystemEntries(options.ProjectDirectory).Any())
                {
                    throw new InvalidOperationException("The destination is not empty and has no scaffolding language metadata. Its language consistency cannot be verified. Generate in a new folder; existing projects are not converted automatically.");
                }

                return;
            }

            GenerationMetadata? metadata;
            try
            {
                metadata = JsonSerializer.Deserialize<GenerationMetadata>(File.ReadAllText(metadataPath), _serializerOptions);
            }
            catch (JsonException exception)
            {
                throw new InvalidOperationException("The scaffolding language metadata is invalid. Existing files were left untouched.", exception);
            }

            if (metadata == null || metadata.SchemaVersion != 1 || metadata != FromOptions(options))
            {
                throw new InvalidOperationException("The destination was generated with different language preferences or unsupported metadata. Use the original preferences or generate in a new folder. Existing files were left untouched.");
            }
        }
    }
}
