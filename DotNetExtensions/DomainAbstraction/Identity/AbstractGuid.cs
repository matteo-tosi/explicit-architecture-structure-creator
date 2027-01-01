namespace DotNetExtensions.Identity
{
    public abstract record class AbstractGuid
    {
        public Guid Id { get; private set; }

        public AbstractGuid()
        {
            this.Id = Guid.NewGuid();

            this.EnsureValidState();
        }

        public AbstractGuid(Guid id)
        {
            this.Id = id;

            this.EnsureValidState();
        }

        public AbstractGuid(string id)
        {
            this.Id = Guid.Parse(id);

            this.EnsureValidState();
        }

        private void EnsureValidState()
        {
            if (this.Id == default)
            {
                throw new ArgumentNullException(nameof(this.Id));
            }
        }
    }
}
