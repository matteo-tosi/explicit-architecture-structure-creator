using DotNetExtensions.DomainAbstraction.Event.Domain;
using {{ProjectName}}.Core.Port.{{Code_Notification}};
using {{ProjectName}}.Core.SharedKernel.Component.{{Code_Note}}Component.DomainEvent;

namespace {{ProjectName}}.Core.Component.{{Code_Note}}Component.Application.Listener
{
    /// <summary>
    /// {{Comment_NoteCreatedListener}}
    /// </summary>
    public sealed class {{Code_NoteCreated}}Listener : AbstractDomainEventHandler<{{Code_NoteCreated}}DomainEvent>
    {
        private readonly I{{Code_Notifier}} _{{Code_notifier}};
        public {{Code_NoteCreated}}Listener(I{{Code_Notifier}} {{Code_notifier}})
        {
            _{{Code_notifier}} = {{Code_notifier}};
        }
        public override Task Handle({{Code_NoteCreated}}DomainEvent {{Code_notification}}, CancellationToken {{Code_cancellationToken}} = default)
            => _{{Code_notifier}}.{{Code_NotifyAsync}}($"{{Message_NoteCreated}}", {{Code_cancellationToken}});
    }
}
