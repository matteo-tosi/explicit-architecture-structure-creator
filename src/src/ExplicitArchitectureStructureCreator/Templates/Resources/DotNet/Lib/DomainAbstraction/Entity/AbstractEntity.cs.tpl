using DotNetExtensions.DomainAbstraction.Event.Domain;

namespace DotNetExtensions.DomainAbstraction.Entity
{
    /// <summary>
    /// {{Comment_AbstractEntity}}
    /// </summary>
    public abstract class AbstractEntity
    {
        private readonly List<AbstractDomainEvent> _{{Code_domainEvents}} = new();

        public IReadOnlyCollection<AbstractDomainEvent> DomainEvents => _{{Code_domainEvents}}.AsReadOnly();

        public void ClearDomainEvents() => _{{Code_domainEvents}}.Clear();

        protected void AddDomainEvent(AbstractDomainEvent domainEvent) => _{{Code_domainEvents}}.Add(domainEvent);

        protected void RemoveDomainEvent(AbstractDomainEvent domainEvent) => _{{Code_domainEvents}}.Remove(domainEvent);
    }
}
