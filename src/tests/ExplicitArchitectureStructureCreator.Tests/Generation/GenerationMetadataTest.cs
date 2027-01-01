using ExplicitArchitectureStructureCreator.Generation;
using ExplicitArchitectureStructureCreator.Model;

namespace ExplicitArchitectureStructureCreator.Tests.Generation
{
    [TestClass]
    public sealed class GenerationMetadataTest
    {
        [TestMethod]
        public void Destination_WithSamePreferences_AllowsRerunWithoutOverwriting()
        {
            WithTemporaryOptions(options =>
            {
                var writer = new FileSystemWriter();
                var metadata = GenerationMetadata.FromOptions(options).ToGeneratedItem();
                writer.Write(options.ProjectDirectory, new[] { metadata }, false);
                GenerationMetadata.ValidateDestination(options);
                var result = writer.Write(options.ProjectDirectory, new[] { metadata }, false);
                Assert.AreEqual(WriteOutcome.AlreadyExists, result.Single().Outcome);
            });
        }

        [TestMethod]
        public void Destination_WithDifferentPreferences_RejectsWithoutChanges()
        {
            WithTemporaryOptions(options =>
            {
                var writer = new FileSystemWriter();
                writer.Write(options.ProjectDirectory, new[] { GenerationMetadata.FromOptions(options).ToGeneratedItem() }, false);
                var before = File.ReadAllText(Path.Combine(options.ProjectDirectory, GenerationMetadata.FILE_NAME));
                Assert.ThrowsException<InvalidOperationException>(() => GenerationMetadata.ValidateDestination(options with { CodeLanguage = NaturalLanguage.Italian }));
                Assert.AreEqual(before, File.ReadAllText(Path.Combine(options.ProjectDirectory, GenerationMetadata.FILE_NAME)));
            });
        }

        [TestMethod]
        public void Destination_EmptyOrMissing_IsAllowedButLegacyAndInvalidMetadataAreRejected()
        {
            WithTemporaryOptions(options =>
            {
                GenerationMetadata.ValidateDestination(options);
                Directory.CreateDirectory(options.ProjectDirectory);
                GenerationMetadata.ValidateDestination(options);
                File.WriteAllText(Path.Combine(options.ProjectDirectory, "legacy.md"), "keep");
                Assert.ThrowsException<InvalidOperationException>(() => GenerationMetadata.ValidateDestination(options));
                File.WriteAllText(Path.Combine(options.ProjectDirectory, GenerationMetadata.FILE_NAME), "{}");
                Assert.ThrowsException<InvalidOperationException>(() => GenerationMetadata.ValidateDestination(options));
                Assert.AreEqual("keep", File.ReadAllText(Path.Combine(options.ProjectDirectory, "legacy.md")));
            });
        }

        [TestMethod]
        public void DryRun_DoesNotWriteMetadataOrCreateDestination()
        {
            WithTemporaryOptions(options =>
            {
                GenerationMetadata.ValidateDestination(options);
                new FileSystemWriter().Write(options.ProjectDirectory, new[] { GenerationMetadata.FromOptions(options).ToGeneratedItem() }, true);
                Assert.IsFalse(Directory.Exists(options.ProjectDirectory));
            });
        }

        private static void WithTemporaryOptions(Action<GenerationOptions> action)
        {
            var root = Path.Combine(Path.GetTempPath(), "scaffolding-metadata-" + Guid.NewGuid().ToString("N"));
            var options = new GenerationOptions { ProjectName = "Shop", OutputDirectory = root };
            try
            {
                action(options);
            }
            finally
            {
                if (Directory.Exists(root))
                {
                    Directory.Delete(root, true);
                }
            }
        }
    }
}
