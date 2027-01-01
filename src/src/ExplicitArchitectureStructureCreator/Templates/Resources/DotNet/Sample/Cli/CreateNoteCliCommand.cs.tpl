using DotNetExtensions.Mediator.Cqrs;
using {{ProjectName}}.Core.Component.{{Code_Note}}Component.Application.Command.{{Code_CreateNote}};
using {{ProjectName}}.Core.Component.{{Code_Note}}Component.Application.Query.{{Code_GetNote}};

namespace {{ProjectName}}.Cli.Commands.{{Code_Note}}Component
{
    /// <summary>
    /// {{Comment_CreateNoteCliCommand}}
    /// </summary>
    internal sealed class {{Code_CreateNote}}CliCommand : ICliCommand
    {
        private readonly ICqrsEventPublisher _{{Code_publisher}};
        public {{Code_CreateNote}}CliCommand(ICqrsEventPublisher {{Code_publisher}})
        {
            _{{Code_publisher}} = {{Code_publisher}};
        }
        public string {{Code_Name}} => "{{Code_CreateNoteVerb}}";
        public string {{Code_Usage}} => "{{Message_CreateNoteUsage}}";
        public async Task<int> {{Code_ExecuteAsync}}(IReadOnlyList<string> {{Code_arguments}}, CancellationToken {{Code_cancellationToken}} = default)
        {
            if ({{Code_arguments}}.Count == 0)
            {
                Console.Error.WriteLine($"{{Message_Usage}}{this.{{Code_Usage}}}");
                return 1;
            }
            var {{Code_created}} = await _{{Code_publisher}}.Send(new {{Code_CreateNote}}Command({{Code_arguments}}[0], {{Code_arguments}}.ElementAtOrDefault(1)), {{Code_cancellationToken}});
            var {{Code_note}} = await _{{Code_publisher}}.Send(new {{Code_GetNote}}Query({{Code_created}}.{{Code_NoteIdentifier}}), {{Code_cancellationToken}});
            Console.WriteLine($"{ {{Code_note}}!.{{Code_NoteIdentifier}} } | { {{Code_note}}.{{Code_Title}} } | { {{Code_note}}.{{Code_Content}} } | { {{Code_note}}.{{Code_CreatedAtCoordinatedUniversalTime}}:u}");
            return 0;
        }
    }
}
