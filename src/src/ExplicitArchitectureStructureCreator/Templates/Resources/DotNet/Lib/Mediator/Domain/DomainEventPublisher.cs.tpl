namespace DotNetExtensions.Mediator.Domain
{
    public class DomainEventPublisher : MediatR.Mediator, IDomainEventPublisher
    {
        public DomainEventPublisher(IServiceProvider serviceProvider)
            : base(serviceProvider)
        { }
    }
}
