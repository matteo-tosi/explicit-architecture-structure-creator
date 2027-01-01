using DotNetExtensions.DomainAbstraction.Event.Cqrs;

namespace {{ProjectName}}.Core.Component.{{Code_Note}}Component.Application.Query.{{Code_GetNote}}
{
    /// <summary>
    /// {{Comment_GetNoteQueryHandler}}
    /// </summary>
    public sealed class {{Code_GetNote}}QueryHandler : AbstractQueryEventHandler<{{Code_GetNote}}Query, {{Code_GetNote}}QueryResult?>
    {
        private readonly I{{Code_Note}}Query _{{Code_noteQuery}};
        public {{Code_GetNote}}QueryHandler(I{{Code_Note}}Query {{Code_noteQuery}})
        {
            _{{Code_noteQuery}} = {{Code_noteQuery}};
        }
        public override Task<{{Code_GetNote}}QueryResult?> Handle({{Code_GetNote}}Query {{Code_request}}, CancellationToken {{Code_cancellationToken}})
            => _{{Code_noteQuery}}.{{Code_GetNoteAsync}}({{Code_request}}, {{Code_cancellationToken}});
    }
}
