namespace DotNetExtensions.Mediator.Cqrs
{
    public class CqrsEventPublisher : MediatR.Mediator, ICqrsEventPublisher
    {
        public CqrsEventPublisher(IServiceProvider serviceProvider)
            : base(serviceProvider)
        { }
    }
}
