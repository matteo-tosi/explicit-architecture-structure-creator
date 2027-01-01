using System.Linq.Expressions;
using DotNetExtensions.DomainAbstraction.Exception;
using DotNetExtensions.Mediator.Domain;
using {{ProjectName}}.Core.Component.{{Code_Note}}Component.Application.Repository;
using {{ProjectName}}.Core.Component.{{Code_Note}}Component.Domain.{{Code_Note}}Aggregate;
using {{ProjectName}}.Core.SharedKernel.Component.{{Code_Note}}Component.{{Code_Note}}Aggregate;

namespace {{ProjectName}}.Infrastructure.{{Code_Persistence}}.{{Code_InMemory}}.Component.{{Code_Note}}Component.{{Code_Note}}Aggregate
{
    /// <summary>
    /// {{Comment_InMemoryNoteRepository}}
    /// </summary>
    internal sealed class {{Code_InMemoryNoteRepository}} : I{{Code_Note}}Repository
    {
        private readonly {{Code_InMemoryNoteStore}} _{{Code_store}};
        private readonly IDomainEventPublisher _{{Code_domainEventPublisher}};
        public {{Code_InMemoryNoteRepository}}({{Code_InMemoryNoteStore}} {{Code_store}}, IDomainEventPublisher {{Code_domainEventPublisher}})
        {
            _{{Code_store}} = {{Code_store}};
            _{{Code_domainEventPublisher}} = {{Code_domainEventPublisher}};
        }
        public Task<{{Code_Note}}> LoadAsync({{Code_NoteIdentifier}} {{Code_key}}, CancellationToken {{Code_cancellationToken}} = default)
            => _{{Code_store}}.{{Code_Notes}}.TryGetValue({{Code_key}}.Id, out var {{Code_note}})
                ? Task.FromResult({{Code_note}})
                : throw new AggregateNotFoundException(nameof({{Code_Note}}), {{Code_key}});
        public Task<IEnumerable<{{Code_Note}}>> FindAsync(Expression<Func<{{Code_Note}}, bool>> {{Code_predicate}}, CancellationToken {{Code_cancellationToken}} = default)
            => Task.FromResult(_{{Code_store}}.{{Code_Notes}}.Values.Where({{Code_predicate}}.Compile()).ToList().AsEnumerable());
        public async Task<{{Code_Note}}?> FirstOrDefaultAsync(Expression<Func<{{Code_Note}}, bool>> {{Code_predicate}}, CancellationToken {{Code_cancellationToken}} = default)
            => (await this.FindAsync({{Code_predicate}}, {{Code_cancellationToken}})).FirstOrDefault();
        public Task<{{Code_Note}}?> SingleOrDefaultAsync(Expression<Func<{{Code_Note}}, bool>> {{Code_predicate}}, CancellationToken {{Code_cancellationToken}} = default)
            => Task.FromResult(_{{Code_store}}.{{Code_Notes}}.Values.SingleOrDefault({{Code_predicate}}.Compile()));
        public void Add({{Code_Note}} {{Code_entity}}) => _{{Code_store}}.{{Code_Notes}}[{{Code_entity}}.Id.Id] = {{Code_entity}};
        public void AddRange(IEnumerable<{{Code_Note}}> {{Code_entities}})
        {
            foreach (var {{Code_entity}} in {{Code_entities}})
            {
                this.Add({{Code_entity}});
            }
        }
        public void Remove({{Code_Note}} {{Code_entity}}) => _ = _{{Code_store}}.{{Code_Notes}}.TryRemove({{Code_entity}}.Id.Id, out _);
        public void RemoveRange(IEnumerable<{{Code_Note}}> {{Code_entities}})
        {
            foreach (var {{Code_entity}} in {{Code_entities}})
            {
                this.Remove({{Code_entity}});
            }
        }
        public async Task SaveAsync({{Code_Note}} {{Code_aggregateRoot}}, CancellationToken {{Code_cancellationToken}} = default)
        {
            this.Add({{Code_aggregateRoot}});
            foreach (var {{Code_domainEvent}} in {{Code_aggregateRoot}}.DomainEvents.ToList())
            {
                await _{{Code_domainEventPublisher}}.Publish({{Code_domainEvent}}, {{Code_cancellationToken}});
            }
            {{Code_aggregateRoot}}.ClearDomainEvents();
        }
    }
}
