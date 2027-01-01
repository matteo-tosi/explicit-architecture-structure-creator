using DotNetExtensions.DomainAbstraction.Exception;
using DotNetExtensions.Mediator.DiRegisterHelper;
using {{ProjectName}}.Cli;
using {{ProjectName}}.Core;
using {{ProjectName}}.Infrastructure;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

// {{Comment_CompositionRoot}}
var {{Code_services}} = new ServiceCollection();
{{Code_services}}.AddLogging({{Code_logging}} => {{Code_logging}}.AddSimpleConsole({{Code_options}} => {{Code_options}}.SingleLine = true));
{{Code_services}}.AddCqrsMediator(CoreAssembly.Assembly); // {{Comment_RegisterHandlers}}
{{Code_services}}.AddInfrastructure(); // {{Comment_RegisterAdapters}}

// {{Comment_RegisterCliCommands}}
{{CliCommandRegistrations}}

await using var {{Code_serviceProvider}} = {{Code_services}}.BuildServiceProvider();
await using var {{Code_scope}} = {{Code_serviceProvider}}.CreateAsyncScope();
var {{Code_commands}} = {{Code_scope}}.ServiceProvider.GetServices<ICliCommand>().ToList();
var {{Code_verb}} = args.FirstOrDefault();
var {{Code_command}} = {{Code_commands}}.FirstOrDefault({{Code_availableCommand}} => string.Equals({{Code_availableCommand}}.{{Code_Name}}, {{Code_verb}}, StringComparison.OrdinalIgnoreCase));
if ({{Code_command}} == null)
{
    Console.WriteLine("{{Message_CliUsage}}");
    foreach (var {{Code_availableCommand}} in {{Code_commands}})
    {
        Console.WriteLine($"  { {{Code_availableCommand}}.{{Code_Usage}} }");
    }
    return {{Code_verb}} == null ? 0 : 1;
}
try
{
    return await {{Code_command}}.{{Code_ExecuteAsync}}(args.Skip(1).ToList());
}
catch (DomainException {{Code_exception}})
{
    Console.Error.WriteLine($"{{Message_Error}}{ {{Code_exception}}.Message }");
    return 1;
}
