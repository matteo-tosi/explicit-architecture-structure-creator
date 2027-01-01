namespace {{ProjectName}}.Cli.Commands
{
    /// <summary>
    /// {{Comment_InfoCliCommand}}
    /// </summary>
    internal sealed class {{Code_Info}}CliCommand : ICliCommand
    {
        public string {{Code_Name}} => "{{Code_InfoVerb}}";
        public string {{Code_Usage}} => "{{Message_InfoUsage}}";
        public Task<int> {{Code_ExecuteAsync}}(IReadOnlyList<string> {{Code_arguments}}, CancellationToken {{Code_cancellationToken}} = default)
        {
            Console.WriteLine("{{Message_ApplicationInfo}}");
            return Task.FromResult(0);
        }
    }
}
