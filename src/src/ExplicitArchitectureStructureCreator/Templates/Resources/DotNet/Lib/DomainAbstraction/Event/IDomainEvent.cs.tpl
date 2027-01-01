namespace DotNetExtensions.DomainAbstraction.Event
{
    /// <summary>
    /// {{Comment_DomainEvent}}
    /// </summary>
    public interface IDomainEvent
    {
        Guid EventId { get; }

        DateTime OccurredAtUtc { get; }
    }
}
