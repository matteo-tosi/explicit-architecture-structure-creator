using DotNetExtensions.Mediator.Cqrs;

namespace DotNetExtensions.DomainAbstraction.Event.Cqrs
{
    /// <summary>
    /// {{Comment_AbstractQueryEvent}}
    /// </summary>
    public abstract class AbstractQueryEvent<TResponse> : AbstractEventBase, IQueryEvent<TResponse>
    {
        protected AbstractQueryEvent()
            : base()
        { }

        protected AbstractQueryEvent(Guid id, DateTime dateOccurred)
            : base(id, dateOccurred)
        { }
    }
}
