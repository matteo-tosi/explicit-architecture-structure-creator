namespace DotNetExtensions.DomainAbstraction.Event
{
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
