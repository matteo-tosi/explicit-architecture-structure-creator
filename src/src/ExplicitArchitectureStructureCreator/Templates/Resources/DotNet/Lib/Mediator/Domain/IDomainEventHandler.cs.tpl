using MediatR;

namespace DotNetExtensions.Mediator.Domain
{
    /// <summary>
    /// {{Comment_DomainEventHandler}}
    /// </summary>
    public interface IDomainEventHandler<in TRequest> : INotificationHandler<TRequest>
        where TRequest : IDomainEvent
    { }
}
