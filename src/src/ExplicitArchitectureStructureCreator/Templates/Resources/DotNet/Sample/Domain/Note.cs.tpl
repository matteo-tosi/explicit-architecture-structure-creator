using DotNetExtensions.DomainAbstraction.Entity;
using DotNetExtensions.DomainAbstraction.Exception;
using {{ProjectName}}.Core.SharedKernel.Component.{{Code_Note}}Component.DomainEvent;
using {{ProjectName}}.Core.SharedKernel.Component.{{Code_Note}}Component.{{Code_Note}}Aggregate;

namespace {{ProjectName}}.Core.Component.{{Code_Note}}Component.Domain.{{Code_Note}}Aggregate
{
    /// <summary>
    /// {{Comment_Note}}
    /// </summary>
    public sealed class {{Code_Note}} : AbstractAggregateRoot<{{Code_NoteIdentifier}}>
    {
        public const int {{Code_TitleMaximumLength}} = 100;
        public string {{Code_Title}} { get; private set; }
        public string {{Code_Content}} { get; private set; }
        public DateTime {{Code_CreatedAtCoordinatedUniversalTime}} { get; private set; }

        private {{Code_Note}}({{Code_NoteIdentifier}} {{Code_identifier}}, string {{Code_title}}, string {{Code_content}}, DateTime {{Code_createdAtCoordinatedUniversalTime}})
            : base({{Code_identifier}})
        {
            this.{{Code_Title}} = {{Code_title}};
            this.{{Code_Content}} = {{Code_content}};
            this.{{Code_CreatedAtCoordinatedUniversalTime}} = {{Code_createdAtCoordinatedUniversalTime}};
        }

        public static {{Code_Note}} {{Code_Create}}({{Code_NoteIdentifier}} {{Code_identifier}}, string {{Code_title}}, string? {{Code_content}}, DateTime {{Code_createdAtCoordinatedUniversalTime}})
        {
            var {{Code_note}} = new {{Code_Note}}({{Code_identifier}}, {{Code_title}}?.Trim() ?? string.Empty, {{Code_content}}?.Trim() ?? string.Empty, {{Code_createdAtCoordinatedUniversalTime}});
            {{Code_note}}.{{Code_EnsureValidState}}();
            {{Code_note}}.AddDomainEvent(new {{Code_NoteCreated}}DomainEvent({{Code_note}}.Id, {{Code_note}}.{{Code_Title}}));
            return {{Code_note}};
        }

        public void {{Code_Rename}}(string {{Code_title}})
        {
            this.{{Code_Title}} = {{Code_title}}?.Trim() ?? string.Empty;
            this.{{Code_EnsureValidState}}();
        }

        private void {{Code_EnsureValidState}}()
        {
            if (string.IsNullOrWhiteSpace(this.{{Code_Title}}))
            {
                throw new DomainException("{{Message_TitleRequired}}");
            }
            if (this.{{Code_Title}}.Length > {{Code_TitleMaximumLength}})
            {
                throw new DomainException($"{{Message_TitleTooLong}}");
            }
        }
    }
}
