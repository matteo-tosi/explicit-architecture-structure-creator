namespace ExplicitArchitectureStructureCreator.Generation
{
    /// <summary>
    /// A folder (Content is null) or a file to create, with a path relative to the project folder.
    /// </summary>
    internal sealed record GeneratedItem(string RelativePath, string? Content)
    {
        public bool IsFolder => this.Content == null;

        public static GeneratedItem Folder(string relativePath) => new(Normalize(relativePath), null);

        public static GeneratedItem File(string relativePath, string content) => new(Normalize(relativePath), content);

        private static string Normalize(string relativePath)
            => relativePath.Replace('\\', '/').Trim('/');
    }

    internal enum WriteOutcome
    {
        Created,
        AlreadyExists,
        WouldCreate
    }

    internal sealed record WriteResult(GeneratedItem Item, string FullPath, WriteOutcome Outcome);
}
