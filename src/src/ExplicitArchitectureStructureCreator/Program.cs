using ExplicitArchitectureStructureCreator.Cli;
using ExplicitArchitectureStructureCreator.Generation;
using ExplicitArchitectureStructureCreator.Templates;

namespace ExplicitArchitectureStructureCreator
{
    internal static class Program
    {
        private const int EXIT_OK = 0;
        private const int EXIT_INVALID_ARGUMENTS = 1;
        private const int EXIT_CANCELLED = 2;
        private const int EXIT_FAILURE = 3;

        private static int Main(string[] args)
        {
            var reporter = new ConsoleReporter(Console.Out);
            var arguments = CommandLineParser.Parse(args);

            if (arguments.ShowHelp)
            {
                Console.WriteLine(CommandLineParser.HELP_TEXT);
                return EXIT_OK;
            }

            reporter.WriteBanner();

            if (arguments.Errors.Count > 0)
            {
                arguments.Errors.ForEach(reporter.WriteError);
                Console.WriteLine("Use --help to see the available options.");
                return EXIT_INVALID_ARGUMENTS;
            }

            var options = arguments.NonInteractive
                ? InteractiveWizard.FromArgumentsOnly(arguments, Console.Out)
                : new InteractiveWizard(Console.In, Console.Out).Complete(arguments);

            if (options == null)
            {
                Console.WriteLine("Generation cancelled.");
                return arguments.NonInteractive ? EXIT_INVALID_ARGUMENTS : EXIT_CANCELLED;
            }

            try
            {
                reporter.WriteSummaryOfOptions(options);

                var profile = StructureProfileFactory.Create(options.Profile, new TemplateRepository());
                GenerationMetadata.ValidateDestination(options);
                var items = profile.Plan(options).Append(GenerationMetadata.FromOptions(options).ToGeneratedItem()).ToArray();
                var results = new FileSystemWriter().Write(options.ProjectDirectory, items, options.DryRun);

                reporter.WriteResults(results);

                if (!options.DryRun)
                {
                    reporter.WriteNextSteps(options);
                }

                return EXIT_OK;
            }
            catch (InvalidOperationException exception)
            {
                reporter.WriteError(exception.Message);
                return EXIT_FAILURE;
            }
            catch (Exception exception) when (exception is IOException or UnauthorizedAccessException)
            {
                reporter.WriteError($"Cannot write in '{options.ProjectDirectory}': {exception.Message}");
                return EXIT_FAILURE;
            }
        }
    }
}
