using DotNetExtensions.Mediator.Cqrs;

namespace DotNetExtensions.DomainAbstraction.Event.Cqrs
{
    /// <summary>
    /// {{Comment_AbstractCommandEvent}}
    /// </summary>
    public abstract class AbstractCommandEvent<TResponse> : AbstractEventBase, ICommandEvent<TResponse>
    {
        protected AbstractCommandEvent()
            : base()
        { }

        protected AbstractCommandEvent(Guid id, DateTime dateOccurred)
            : base(id, dateOccurred)
        { }
    }
}
