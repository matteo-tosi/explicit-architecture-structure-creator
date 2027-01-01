using DotNetExtensions.Mediator.Cqrs;
using {{ProjectName}}.Core.Component.{{Code_Note}}Component.Application.Command.{{Code_CreateNote}};
using {{ProjectName}}.Core.Component.{{Code_Note}}Component.Application.Query.{{Code_GetNote}};
using Microsoft.AspNetCore.Mvc;

namespace {{ProjectName}}.Web.Api.Controllers.{{Code_Note}}Component
{
    /// <summary>
    /// {{Comment_NoteController}}
    /// </summary>
    [ApiController]
    [Route("api/{{Code_NoteRoute}}")]
    public sealed class {{Code_Note}}Controller : ControllerBase
    {
        private readonly ICqrsEventPublisher _{{Code_publisher}};
        public {{Code_Note}}Controller(ICqrsEventPublisher {{Code_publisher}})
        {
            _{{Code_publisher}} = {{Code_publisher}};
        }
        [HttpPost]
        public async Task<ActionResult<{{Code_CreateNote}}Response>> {{Code_CreateAsync}}({{Code_CreateNote}}Request {{Code_request}}, CancellationToken {{Code_cancellationToken}})
        {
            var {{Code_result}} = await _{{Code_publisher}}.Send(new {{Code_CreateNote}}Command({{Code_request}}.{{Code_Title}}, {{Code_request}}.{{Code_Content}}), {{Code_cancellationToken}});
            return this.CreatedAtAction(nameof(this.{{Code_GetAsync}}), new { {{Code_identifier}} = {{Code_result}}.{{Code_NoteIdentifier}} }, new {{Code_CreateNote}}Response({{Code_result}}.{{Code_NoteIdentifier}}));
        }
        [HttpGet("{{{Code_identifier}}:guid}")]
        [ActionName(nameof({{Code_GetAsync}}))]
        public async Task<ActionResult<{{Code_GetNote}}QueryResult>> {{Code_GetAsync}}(Guid {{Code_identifier}}, CancellationToken {{Code_cancellationToken}})
        {
            var {{Code_result}} = await _{{Code_publisher}}.Send(new {{Code_GetNote}}Query({{Code_identifier}}), {{Code_cancellationToken}});
            return {{Code_result}} == null ? this.NotFound() : this.Ok({{Code_result}});
        }
    }
    public sealed record {{Code_CreateNote}}Request(string {{Code_Title}}, string? {{Code_Content}});
    public sealed record {{Code_CreateNote}}Response(Guid {{Code_NoteIdentifier}});
}
