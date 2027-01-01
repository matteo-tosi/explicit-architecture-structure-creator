namespace DotNetExtensions.DomainAbstraction.Entity
{
    /// <summary>
    /// {{Comment_AbstractAggregateRoot}}
    /// </summary>
    public abstract class AbstractAggregateRoot<TKey> : AbstractEntity, IAggregateRoot
        where TKey : notnull
    {
        public virtual TKey Id { get; protected set; }

        protected AbstractAggregateRoot(TKey id)
        {
            this.Id = id;
        }
    }
}
