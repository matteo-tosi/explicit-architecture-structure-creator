using System.Linq.Expressions;
using DotNetExtensions.DomainAbstraction.Exception;
using {{ProjectName}}.Core.Component.{{Code_Note}}Component.Application.Repository;
using {{ProjectName}}.Core.Component.{{Code_Note}}Component.Domain.{{Code_Note}}Aggregate;
using {{ProjectName}}.Core.SharedKernel.Component.{{Code_Note}}Component.{{Code_Note}}Aggregate;

namespace {{ProjectName}}.Core.Tests.Fakes
{
    /// <summary>
    /// {{Comment_FakeNoteRepository}}
    /// </summary>
    internal sealed class {{Code_FakeNoteRepository}} : I{{Code_Note}}Repository
    {
        public Dictionary<{{Code_NoteIdentifier}}, {{Code_Note}}> {{Code_Saved}} { get; } = new();
        public Task<{{Code_Note}}> LoadAsync({{Code_NoteIdentifier}} {{Code_key}}, CancellationToken {{Code_cancellationToken}} = default)
            => this.{{Code_Saved}}.TryGetValue({{Code_key}}, out var {{Code_note}})
                ? Task.FromResult({{Code_note}})
                : throw new AggregateNotFoundException(nameof({{Code_Note}}), {{Code_key}});
        public Task<IEnumerable<{{Code_Note}}>> FindAsync(Expression<Func<{{Code_Note}}, bool>> {{Code_predicate}}, CancellationToken {{Code_cancellationToken}} = default)
            => Task.FromResult(this.{{Code_Saved}}.Values.Where({{Code_predicate}}.Compile()).ToList().AsEnumerable());
        public async Task<{{Code_Note}}?> FirstOrDefaultAsync(Expression<Func<{{Code_Note}}, bool>> {{Code_predicate}}, CancellationToken {{Code_cancellationToken}} = default)
            => (await this.FindAsync({{Code_predicate}}, {{Code_cancellationToken}})).FirstOrDefault();
        public Task<{{Code_Note}}?> SingleOrDefaultAsync(Expression<Func<{{Code_Note}}, bool>> {{Code_predicate}}, CancellationToken {{Code_cancellationToken}} = default)
            => Task.FromResult(this.{{Code_Saved}}.Values.SingleOrDefault({{Code_predicate}}.Compile()));
        public void Add({{Code_Note}} {{Code_entity}}) => this.{{Code_Saved}}[{{Code_entity}}.Id] = {{Code_entity}};
        public void AddRange(IEnumerable<{{Code_Note}}> {{Code_entities}})
        {
            foreach (var {{Code_entity}} in {{Code_entities}})
            {
                this.Add({{Code_entity}});
            }
        }
        public void Remove({{Code_Note}} {{Code_entity}}) => _ = this.{{Code_Saved}}.Remove({{Code_entity}}.Id);
        public void RemoveRange(IEnumerable<{{Code_Note}}> {{Code_entities}})
        {
            foreach (var {{Code_entity}} in {{Code_entities}})
            {
                this.Remove({{Code_entity}});
            }
        }
        public Task SaveAsync({{Code_Note}} {{Code_aggregateRoot}}, CancellationToken {{Code_cancellationToken}} = default)
        {
            this.Add({{Code_aggregateRoot}});
            return Task.CompletedTask;
        }
    }
}
