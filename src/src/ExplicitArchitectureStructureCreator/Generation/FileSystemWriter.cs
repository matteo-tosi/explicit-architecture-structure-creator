using System.Text;

namespace ExplicitArchitectureStructureCreator.Generation
{
    /// <summary>
    /// Writes the planned items. It never overwrites: running the tool twice on the same folder is safe.
    /// </summary>
    internal sealed class FileSystemWriter
    {
        private static readonly UTF8Encoding _utf8WithoutBom = new(encoderShouldEmitUTF8Identifier: false);

        public IReadOnlyList<WriteResult> Write(string rootDirectory, IEnumerable<GeneratedItem> items, bool dryRun)
        {
            var results = new List<WriteResult>();

            foreach (var item in items)
            {
                var fullPath = Path.GetFullPath(Path.Combine(rootDirectory, item.RelativePath));
                var exists = item.IsFolder ? Directory.Exists(fullPath) : File.Exists(fullPath);

                if (exists)
                {
                    results.Add(new WriteResult(item, fullPath, WriteOutcome.AlreadyExists));
                    continue;
                }

                if (dryRun)
                {
                    results.Add(new WriteResult(item, fullPath, WriteOutcome.WouldCreate));
                    continue;
                }

                if (item.IsFolder)
                {
                    _ = Directory.CreateDirectory(fullPath);
                }
                else
                {
                    _ = Directory.CreateDirectory(Path.GetDirectoryName(fullPath)!);
                    File.WriteAllText(fullPath, NormalizeLineEndings(item.Content!), _utf8WithoutBom);
                }

                results.Add(new WriteResult(item, fullPath, WriteOutcome.Created));
            }

            return results;
        }

        private static string NormalizeLineEndings(string content)
            => content.Replace("\r\n", "\n").Replace("\n", Environment.NewLine);
    }
}
