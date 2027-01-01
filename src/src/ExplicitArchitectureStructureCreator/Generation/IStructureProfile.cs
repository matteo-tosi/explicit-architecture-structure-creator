using ExplicitArchitectureStructureCreator.Model;

namespace ExplicitArchitectureStructureCreator.Generation
{
    /// <summary>
    /// A profile decides which folders and files make up the generated structure.
    /// To support a new stack add a new implementation and register it in <see cref="StructureProfileFactory"/>.
    /// </summary>
    internal interface IStructureProfile
    {
        ProfileKind Kind { get; }

        IReadOnlyList<GeneratedItem> Plan(GenerationOptions options);
    }

    internal static class StructureProfileFactory
    {
        public static IStructureProfile Create(ProfileKind kind, Templates.TemplateRepository templates)
            => kind switch
            {
                ProfileKind.DotNet => new DotNetProfile(templates),
                ProfileKind.Agnostic => new AgnosticProfile(templates),
                _ => throw new ArgumentOutOfRangeException(nameof(kind), kind, "Unsupported profile.")
            };
    }
}
