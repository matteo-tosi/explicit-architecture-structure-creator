using DotNetExtensions.Mediator.Domain;

namespace DotNetExtensions.DomainAbstraction.Event.Domain
{
    /// <summary>
    /// {{Comment_AbstractDomainEvent}}
    /// </summary>
    public abstract class AbstractDomainEvent : AbstractEventBase, IDomainEvent
    {
        protected AbstractDomainEvent()
            : base()
        { }

        protected AbstractDomainEvent(Guid id, DateTime dateOccurred)
            : base(id, dateOccurred)
        { }
    }
}
