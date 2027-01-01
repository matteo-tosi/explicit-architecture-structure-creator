namespace DotNetExtensions.DomainAbstraction.Event
{
    /// <summary>
    /// {{Comment_AbstractEventBase}}
    /// </summary>
    public abstract class AbstractEventBase
    {
        public Guid Id { get; init; }

        public DateTime DateOccurred { get; init; }

        protected AbstractEventBase()
        {
            this.Id = Guid.NewGuid();
            this.DateOccurred = DateTime.UtcNow;
        }

        protected AbstractEventBase(Guid id, DateTime dateOccurred)
        {
            this.Id = id;
            this.DateOccurred = dateOccurred;
        }
    }
}
