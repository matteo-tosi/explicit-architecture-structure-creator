namespace DotNetExtensions.DomainAbstraction.Event
{
    public abstract class AbstractDomainEvent : IDomainEvent
    {
        public Guid EventId { get; }

        public DateTime OccurredAtUtc { get; }

        protected AbstractDomainEvent(DateTime occurredAtUtc)
        {
            this.EventId = Guid.NewGuid();
            this.OccurredAtUtc = occurredAtUtc;
        }
    }
}
