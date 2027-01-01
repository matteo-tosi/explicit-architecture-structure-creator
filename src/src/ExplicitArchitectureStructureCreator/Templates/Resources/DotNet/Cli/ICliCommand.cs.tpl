namespace {{ProjectName}}.Cli
{
    /// <summary>
    /// {{Comment_CliCommand}}
    /// </summary>
    internal interface ICliCommand
    {
        string {{Code_Name}} { get; }
        string {{Code_Usage}} { get; }
        Task<int> {{Code_ExecuteAsync}}(IReadOnlyList<string> {{Code_arguments}}, CancellationToken {{Code_cancellationToken}} = default);
    }
}
