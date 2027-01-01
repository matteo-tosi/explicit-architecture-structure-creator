using DotNetExtensions.DomainAbstraction.Event.Cqrs;
using {{ProjectName}}.Core.Component.{{Code_Note}}Component.Application.Repository;
using {{ProjectName}}.Core.Component.{{Code_Note}}Component.Domain.{{Code_Note}}Aggregate;
using {{ProjectName}}.Core.Port.{{Code_Clock}};
using {{ProjectName}}.Core.SharedKernel.Component.{{Code_Note}}Component.{{Code_Note}}Aggregate;

namespace {{ProjectName}}.Core.Component.{{Code_Note}}Component.Application.Command.{{Code_CreateNote}}
{
    /// <summary>
    /// {{Comment_CreateNoteCommandHandler}}
    /// </summary>
    public sealed class {{Code_CreateNote}}CommandHandler : AbstractCommandEventHandler<{{Code_CreateNote}}Command, {{Code_CreateNote}}CommandResult>
    {
        private readonly I{{Code_Note}}Repository _{{Code_noteRepository}};
        private readonly I{{Code_Clock}} _{{Code_clock}};

        public {{Code_CreateNote}}CommandHandler(I{{Code_Note}}Repository {{Code_noteRepository}}, I{{Code_Clock}} {{Code_clock}})
        {
            _{{Code_noteRepository}} = {{Code_noteRepository}};
            _{{Code_clock}} = {{Code_clock}};
        }

        public override async Task<{{Code_CreateNote}}CommandResult> Handle({{Code_CreateNote}}Command {{Code_request}}, CancellationToken {{Code_cancellationToken}})
        {
            var {{Code_note}} = {{Code_Note}}.{{Code_Create}}(new {{Code_NoteIdentifier}}(), {{Code_request}}.{{Code_Title}}, {{Code_request}}.{{Code_Content}}, _{{Code_clock}}.{{Code_CurrentCoordinatedUniversalTime}});
            await _{{Code_noteRepository}}.SaveAsync({{Code_note}}, {{Code_cancellationToken}});
            return new {{Code_CreateNote}}CommandResult({{Code_note}}.Id.Id);
        }
    }
}
