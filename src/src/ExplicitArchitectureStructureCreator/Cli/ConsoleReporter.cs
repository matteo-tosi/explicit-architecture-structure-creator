using ExplicitArchitectureStructureCreator.Generation;
using ExplicitArchitectureStructureCreator.Model;

namespace ExplicitArchitectureStructureCreator.Cli
{
    internal sealed class ConsoleReporter
    {
        private readonly TextWriter _output;

        public ConsoleReporter(TextWriter output)
        {
            _output = output;
        }

        public void WriteBanner()
        {
            _output.WriteLine(new string('~', 60));
            _output.WriteLine("  Explicit Architecture structure creator");
            _output.WriteLine("  Project skeleton ready to be developed with Claude Code");
            _output.WriteLine(new string('~', 60));
        }

        public void WriteSummaryOfOptions(GenerationOptions options)
        {
            _output.WriteLine();
            _output.WriteLine($"Project      : {options.ProjectName}");
            _output.WriteLine($"Folder       : {options.ProjectDirectory}");
            _output.WriteLine($"Backend      : {options.Backend}");
            _output.WriteLine($"Frontend     : {options.Frontend}");
            _output.WriteLine($"Comments     : {options.CommentsLanguage}");
            _output.WriteLine($"Code         : {options.CodeLanguage}");
            _output.WriteLine($"AI docs      : {options.AiDocumentationLanguage}");
            _output.WriteLine($"Components   : {(options.Components.Count == 0 ? "(none)" : string.Join(", ", options.Components))}");

            if (options.Profile == ProfileKind.DotNet)
            {
                _output.WriteLine($"Interfaces   : {string.Join(", ", options.UserInterfaces)}");
                var sampleName = options.CodeLanguage == Model.NaturalLanguage.Italian ? "Nota" : "Note";
                _output.WriteLine($"Sample       : {(options.IncludeSample ? $"yes ({sampleName}Component)" : "no")}");
            }

            if (options.IncludeWorkflow)
            {
                _output.WriteLine($"Workflow     : yes (branches {options.ProductionBranch} / {options.IntegrationBranch})");
                foreach (var role in WorkflowDefaults.Roles)
                {
                    _output.WriteLine($"  {WorkflowDefaults.CommandLineName(role),-14}: {options.AgentModels[role]}");
                }
            }
            else
            {
                _output.WriteLine("Workflow     : no");
            }

            if (options.DryRun)
            {
                _output.WriteLine("Mode         : DRY RUN (nothing will be written)");
            }

            _output.WriteLine();
        }

        public void WriteResults(IReadOnlyList<WriteResult> results)
        {
            foreach (var result in results)
            {
                var label = result.Outcome switch
                {
                    WriteOutcome.Created => "created       ",
                    WriteOutcome.WouldCreate => "would create  ",
                    _ => "already exists"
                };

                _output.WriteLine($"[{label}] {result.Item.RelativePath}{(result.Item.IsFolder ? "/" : string.Empty)}");
            }

            var created = results.Count(r => r.Outcome == WriteOutcome.Created);
            var planned = results.Count(r => r.Outcome == WriteOutcome.WouldCreate);
            var skipped = results.Count(r => r.Outcome == WriteOutcome.AlreadyExists);

            _output.WriteLine();
            _output.WriteLine($"Created: {created}  Would create: {planned}  Already existing (left untouched): {skipped}");
        }

        public void WriteNextSteps(GenerationOptions options)
        {
            _output.WriteLine();
            _output.WriteLine("Next steps:");
            _output.WriteLine($"  1. cd \"{options.ProjectDirectory}\"");

            if (options.Profile == ProfileKind.DotNet)
            {
                _output.WriteLine($"  2. dotnet build src/{options.ProjectName}.sln");
                _output.WriteLine($"  3. dotnet test src/{options.ProjectName}.sln   (includes the architecture tests)");
                _output.WriteLine("  4. claude   -> start Claude Code: it reads CLAUDE.md automatically");
            }
            else
            {
                _output.WriteLine("  2. Read docs/architettura/ENFORCEMENT.md and set up the architecture checks for your language");
                _output.WriteLine("  3. claude   -> start Claude Code: it reads CLAUDE.md automatically");
            }

            _output.WriteLine("  Then fill in docs/LINGUAGGIO_UBIQUO.md and the CLAUDE.md of every component.");
        }

        public void WriteError(string message)
        {
            _output.WriteLine($"ERROR: {message}");
        }
    }
}
