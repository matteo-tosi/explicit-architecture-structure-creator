using DotNetExtensions.Mediator.Cqrs;

namespace DotNetExtensions.DomainAbstraction.Event.Cqrs
{
    /// <summary>
    /// {{Comment_AbstractQueryEventHandler}}
    /// </summary>
    public abstract class AbstractQueryEventHandler<TRequest, TResponse> : IQueryEventHandler<TRequest, TResponse>
        where TRequest : IQueryEvent<TResponse>
    {
        public abstract Task<TResponse> Handle(TRequest request, CancellationToken cancellationToken);
    }
}
