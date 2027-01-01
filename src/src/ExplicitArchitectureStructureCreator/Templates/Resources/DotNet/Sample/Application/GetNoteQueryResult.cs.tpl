namespace {{ProjectName}}.Core.Component.{{Code_Note}}Component.Application.Query.{{Code_GetNote}}
{
    /// <summary>
    /// {{Comment_GetNoteQueryResult}}
    /// </summary>
    public sealed record {{Code_GetNote}}QueryResult(Guid {{Code_NoteIdentifier}}, string {{Code_Title}}, string {{Code_Content}}, DateTime {{Code_CreatedAtCoordinatedUniversalTime}});
}
