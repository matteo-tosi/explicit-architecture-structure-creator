using DotNetExtensions.DomainAbstraction.Event;

namespace DotNetExtensions.Cqrs
{
    /// <summary>
    /// {{Comment_CqrsBus}}
    /// </summary>
    public interface ICqrsBus
    {
        Task<TResult> SendAsync<TResult>(ICommand<TResult> command, CancellationToken cancellationToken = default);

        Task<TResult> AskAsync<TResult>(IQuery<TResult> query, CancellationToken cancellationToken = default);
    }

    /// <summary>
    /// {{Comment_DomainEventPublisher}}
    /// </summary>
    public interface IDomainEventPublisher
    {
        Task PublishAsync(IEnumerable<IDomainEvent> domainEvents, CancellationToken cancellationToken = default);
    }
}
