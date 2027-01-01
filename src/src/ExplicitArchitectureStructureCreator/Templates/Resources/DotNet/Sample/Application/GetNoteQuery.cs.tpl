using DotNetExtensions.DomainAbstraction.Event.Cqrs;

namespace {{ProjectName}}.Core.Component.{{Code_Note}}Component.Application.Query.{{Code_GetNote}}
{
    /// <summary>
    /// {{Comment_GetNoteQuery}}
    /// </summary>
    public sealed class {{Code_GetNote}}Query : AbstractQueryEvent<{{Code_GetNote}}QueryResult?>
    {
        public Guid {{Code_NoteIdentifier}} { get; init; }
        public {{Code_GetNote}}Query(Guid {{Code_noteIdentifier}})
        {
            this.{{Code_NoteIdentifier}} = {{Code_noteIdentifier}};
        }
    }
}
