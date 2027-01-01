using DotNetExtensions.DomainAbstraction.Identity;

namespace {{ProjectName}}.Core.SharedKernel.Component.{{Code_Note}}Component.{{Code_Note}}Aggregate
{
    /// <summary>
    /// {{Comment_NoteIdentifier}}
    /// </summary>
    public sealed record class {{Code_NoteIdentifier}} : AbstractGuid
    {
        public {{Code_NoteIdentifier}}() : base() { }
        public {{Code_NoteIdentifier}}(Guid {{Code_value}}) : base({{Code_value}}) { }
        public {{Code_NoteIdentifier}}(string {{Code_value}}) : base({{Code_value}}) { }
    }
}
