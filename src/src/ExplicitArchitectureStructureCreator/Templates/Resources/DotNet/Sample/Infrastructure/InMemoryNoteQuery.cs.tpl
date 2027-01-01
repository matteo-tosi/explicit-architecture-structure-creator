using {{ProjectName}}.Core.Component.{{Code_Note}}Component.Application.Query;
using {{ProjectName}}.Core.Component.{{Code_Note}}Component.Application.Query.{{Code_GetNote}};

namespace {{ProjectName}}.Infrastructure.{{Code_Persistence}}.{{Code_InMemory}}.Component.{{Code_Note}}Component.{{Code_Note}}Aggregate
{
    /// <summary>
    /// {{Comment_InMemoryNoteQuery}}
    /// </summary>
    internal sealed class {{Code_InMemoryNoteQuery}} : I{{Code_Note}}Query
    {
        private readonly {{Code_InMemoryNoteStore}} _{{Code_store}};
        public {{Code_InMemoryNoteQuery}}({{Code_InMemoryNoteStore}} {{Code_store}})
        {
            _{{Code_store}} = {{Code_store}};
        }
        public Task<{{Code_GetNote}}QueryResult?> {{Code_GetNoteAsync}}({{Code_GetNote}}Query {{Code_query}}, CancellationToken {{Code_cancellationToken}} = default)
        {
            var {{Code_result}} = _{{Code_store}}.{{Code_Notes}}.TryGetValue({{Code_query}}.{{Code_NoteIdentifier}}, out var {{Code_note}})
                ? new {{Code_GetNote}}QueryResult({{Code_note}}.Id.Id, {{Code_note}}.{{Code_Title}}, {{Code_note}}.{{Code_Content}}, {{Code_note}}.{{Code_CreatedAtCoordinatedUniversalTime}})
                : null;
            return Task.FromResult({{Code_result}});
        }
    }
}
