namespace DotNetExtensions.DomainAbstraction.Identity
{
    /// <summary>
    /// {{Comment_AbstractGuid}}
    /// </summary>
    public abstract record class AbstractGuid
    {
        public Guid Id { get; private set; }

        protected AbstractGuid()
        {
            this.Id = Guid.NewGuid();

            this.{{Code_EnsureValidState}}();
        }

        protected AbstractGuid(Guid id)
        {
            this.Id = id;

            this.{{Code_EnsureValidState}}();
        }

        protected AbstractGuid(string id)
        {
            this.Id = Guid.Parse(id);

            this.{{Code_EnsureValidState}}();
        }

        // {{Comment_SealedToString}}
        public sealed override string ToString() => this.Id.ToString();

        private void {{Code_EnsureValidState}}()
        {
            if (this.Id == default)
            {
                throw new ArgumentNullException(nameof(this.Id));
            }
        }
    }
}
