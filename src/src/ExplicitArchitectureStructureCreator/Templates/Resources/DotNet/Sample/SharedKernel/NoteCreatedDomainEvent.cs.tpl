using DotNetExtensions.DomainAbstraction.Event.Domain;
using {{ProjectName}}.Core.SharedKernel.Component.{{Code_Note}}Component.{{Code_Note}}Aggregate;

namespace {{ProjectName}}.Core.SharedKernel.Component.{{Code_Note}}Component.DomainEvent
{
    /// <summary>
    /// {{Comment_NoteCreatedDomainEvent}}
    /// </summary>
    public sealed class {{Code_NoteCreated}}DomainEvent : AbstractDomainEvent
    {
        public {{Code_NoteIdentifier}} {{Code_NoteIdentifier}} { get; init; }
        public string {{Code_Title}} { get; init; }
        public {{Code_NoteCreated}}DomainEvent({{Code_NoteIdentifier}} {{Code_noteIdentifier}}, string {{Code_title}})
        {
            this.{{Code_NoteIdentifier}} = {{Code_noteIdentifier}};
            this.{{Code_Title}} = {{Code_title}};
        }
    }
}
