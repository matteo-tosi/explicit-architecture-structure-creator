using DotNetExtensions.DomainAbstraction.Event.Cqrs;

namespace {{ProjectName}}.Core.Component.{{Code_Note}}Component.Application.Command.{{Code_CreateNote}}
{
    /// <summary>
    /// {{Comment_CreateNoteCommand}}
    /// </summary>
    public sealed class {{Code_CreateNote}}Command : AbstractCommandEvent<{{Code_CreateNote}}CommandResult>
    {
        public string {{Code_Title}} { get; init; }
        public string? {{Code_Content}} { get; init; }

        public {{Code_CreateNote}}Command(string {{Code_title}}, string? {{Code_content}})
        {
            this.{{Code_Title}} = {{Code_title}};
            this.{{Code_Content}} = {{Code_content}};
        }
    }
}
