using System.Linq.Expressions;
using DotNetExtensions.DomainAbstraction.Entity;

namespace DotNetExtensions.DomainAbstraction.Repository
{
    /// <summary>
    /// {{Comment_Repository}}
    /// </summary>
    public interface IRepository<TAggregateRoot, TAggregateRootKey>
        where TAggregateRoot : AbstractAggregateRoot<TAggregateRootKey>
        where TAggregateRootKey : notnull
    {
        Task<TAggregateRoot?> SingleOrDefaultAsync(Expression<Func<TAggregateRoot, bool>> predicate, CancellationToken cancellationToken = default);

        Task<TAggregateRoot?> FirstOrDefaultAsync(Expression<Func<TAggregateRoot, bool>> predicate, CancellationToken cancellationToken = default);

        Task<IEnumerable<TAggregateRoot>> FindAsync(Expression<Func<TAggregateRoot, bool>> predicate, CancellationToken cancellationToken = default);

        void Add(TAggregateRoot entity);

        void AddRange(IEnumerable<TAggregateRoot> entities);

        void Remove(TAggregateRoot entity);

        void RemoveRange(IEnumerable<TAggregateRoot> entities);

        /// <summary>
        /// {{Comment_SaveAggregate}}
        /// </summary>
        Task SaveAsync(TAggregateRoot aggregateRoot, CancellationToken cancellationToken = default);

        /// <exception cref="Exception.AggregateNotFoundException">{{Comment_AggregateNotFound}}</exception>
        Task<TAggregateRoot> LoadAsync(TAggregateRootKey key, CancellationToken cancellationToken = default);
    }
}
