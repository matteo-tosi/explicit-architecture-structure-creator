using System.Linq.Expressions;
using DotNetExtensions.DomainAbstraction.Entity;
using DotNetExtensions.Mediator.Domain;
using Microsoft.EntityFrameworkCore;

namespace DotNetExtensions.DomainAbstraction.Repository
{
    /// <summary>
    /// {{Comment_AbstractRepository}}
    /// </summary>
    public abstract class AbstractRepository<TAggregateRoot, TAggregateRootKey> : IRepository<TAggregateRoot, TAggregateRootKey>
        where TAggregateRoot : AbstractAggregateRoot<TAggregateRootKey>
        where TAggregateRootKey : notnull
    {
        private readonly DbContext _{{Code_context}};
        private readonly IDomainEventPublisher _{{Code_domainEventPublisher}};

        protected AbstractRepository(DbContext context, IDomainEventPublisher domainEventPublisher)
        {
            _{{Code_context}} = context;
            _{{Code_domainEventPublisher}} = domainEventPublisher;
        }

        public virtual async Task SaveAsync(TAggregateRoot aggregateRoot, CancellationToken cancellationToken = default)
        {
            _ = await _{{Code_context}}.SaveChangesAsync(cancellationToken);

            foreach (var {{Code_domainEvent}} in aggregateRoot.DomainEvents.ToList())
            {
                await _{{Code_domainEventPublisher}}.Publish({{Code_domainEvent}}, cancellationToken);
            }

            aggregateRoot.ClearDomainEvents();
        }

        public virtual void Add(TAggregateRoot entity) => throw new NotImplementedException();

        public virtual void AddRange(IEnumerable<TAggregateRoot> entities) => throw new NotImplementedException();

        public virtual Task<IEnumerable<TAggregateRoot>> FindAsync(Expression<Func<TAggregateRoot, bool>> predicate, CancellationToken cancellationToken = default)
            => throw new NotImplementedException();

        public virtual async Task<TAggregateRoot?> FirstOrDefaultAsync(Expression<Func<TAggregateRoot, bool>> predicate, CancellationToken cancellationToken = default)
            => (await this.FindAsync(predicate, cancellationToken)).FirstOrDefault();

        public virtual Task<TAggregateRoot> LoadAsync(TAggregateRootKey key, CancellationToken cancellationToken = default)
            => throw new NotImplementedException();

        public virtual void Remove(TAggregateRoot entity) => throw new NotImplementedException();

        public virtual void RemoveRange(IEnumerable<TAggregateRoot> entities) => throw new NotImplementedException();

        public virtual Task<TAggregateRoot?> SingleOrDefaultAsync(Expression<Func<TAggregateRoot, bool>> predicate, CancellationToken cancellationToken = default)
            => throw new NotImplementedException();
    }
}
