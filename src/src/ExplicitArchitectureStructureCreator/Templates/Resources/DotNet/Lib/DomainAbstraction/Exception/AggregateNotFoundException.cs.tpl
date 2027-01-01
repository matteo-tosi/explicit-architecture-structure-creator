namespace DotNetExtensions.DomainAbstraction.Exception
{
    public sealed class AggregateNotFoundException : System.Exception
    {
        public AggregateNotFoundException(string aggregateName, object id)
            : base($"{{Message_AggregateNotFound}}")
        { }
    }
}
