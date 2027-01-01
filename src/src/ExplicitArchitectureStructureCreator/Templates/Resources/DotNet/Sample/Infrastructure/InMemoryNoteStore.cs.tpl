using System.Collections.Concurrent;
using {{ProjectName}}.Core.Component.{{Code_Note}}Component.Domain.{{Code_Note}}Aggregate;

namespace {{ProjectName}}.Infrastructure.{{Code_Persistence}}.{{Code_InMemory}}.Component.{{Code_Note}}Component.{{Code_Note}}Aggregate
{
    /// <summary>
    /// {{Comment_InMemoryNoteStore}}
    /// </summary>
    internal sealed class {{Code_InMemoryNoteStore}}
    {
        public ConcurrentDictionary<Guid, {{Code_Note}}> {{Code_Notes}} { get; } = new();
    }
}
