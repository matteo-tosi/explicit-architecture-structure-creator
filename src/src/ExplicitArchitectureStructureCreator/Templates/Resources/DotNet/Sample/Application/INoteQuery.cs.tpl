using {{ProjectName}}.Core.Component.{{Code_Note}}Component.Application.Query.{{Code_GetNote}};

namespace {{ProjectName}}.Core.Component.{{Code_Note}}Component.Application.Query
{
    /// <summary>
    /// {{Comment_NoteQuery}}
    /// </summary>
    public interface I{{Code_Note}}Query
    {
        Task<{{Code_GetNote}}QueryResult?> {{Code_GetNoteAsync}}({{Code_GetNote}}Query {{Code_query}}, CancellationToken {{Code_cancellationToken}} = default);
    }
}
