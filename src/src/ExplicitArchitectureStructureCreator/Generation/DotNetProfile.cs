using ExplicitArchitectureStructureCreator.Model;
using ExplicitArchitectureStructureCreator.Templates;
using ExplicitArchitectureStructureCreator.Templates.Localization;

namespace ExplicitArchitectureStructureCreator.Generation
{
    /// <summary>
    /// .NET 8 solution that builds and tests out of the box, plus the Claude Code instructions.
    /// </summary>
    internal sealed class DotNetProfile : IStructureProfile
    {
        private const string PROFILE_FOLDER = "DotNet";
        private const string GIT_KEEP = ".gitkeep";

        private readonly TemplateRepository _templates;

        public DotNetProfile(TemplateRepository templates)
        {
            _templates = templates;
        }

        public ProfileKind Kind => ProfileKind.DotNet;

        public IReadOnlyList<GeneratedItem> Plan(GenerationOptions options)
        {
            var names = new ProjectNames(options.ProjectName);
            var values = this.BuildValues(options, names);
            var plan = new PlanBuilder(_templates, values, PROFILE_FOLDER, options.AiDocumentationLanguage);

            PlanRoot(plan, options);
            GuardrailPlan.Plan(plan, options, GetAllComponents(options), $"src/user-interface/{names.Project}.Web.App");
            WorkflowPlan.Plan(plan, options);
            PlanLibrary(plan);
            PlanCore(plan, options, names);
            PlanInfrastructure(plan, options, names);
            PlanUserInterfaces(plan, options, names);
            PlanTests(plan, options, names);

            plan.Content($"src/{names.Project}.sln", SolutionFileBuilder.Build(GetSolutionProjects(options, names)));

            return plan.Items;
        }

        private static void PlanRoot(PlanBuilder plan, GenerationOptions options)
        {
            _ = plan
                .File("CLAUDE.md", "Common/CLAUDE.md", notes: "Root")
                .File("README.md", "DotNet/README.md")
                .File(".editorconfig", "DotNet/editorconfig")
                .File(".gitignore", "DotNet/gitignore")
                .File("Directory.Build.props", "DotNet/Directory.Build.props")
                .File("docs/architettura/EXPLICIT_ARCHITECTURE.md", "Common/docs/EXPLICIT_ARCHITECTURE.md")
                .File("docs/architettura/CONVENZIONI_NAMING.md", "Common/docs/CONVENZIONI_NAMING.md", notes: "Naming")
                .File("docs/adr/0000-template.md", "Common/docs/adr/0000-template.md")
                .File("docs/adr/0001-scelte-architetturali.md", "Common/docs/adr/0001-scelte-architetturali.md")
                .File("docs/LINGUAGGIO_UBIQUO.md", "Common/docs/LINGUAGGIO_UBIQUO.md");

            foreach (var command in CommonPlan.SlashCommands)
            {
                _ = plan.File($".claude/commands/{command}.md", $"Common/commands/{command}.md");
            }
        }

        private static void PlanLibrary(PlanBuilder plan)
        {
            const string LIB = "lib/DotNetExtensions";

            _ = plan
                .File($"{LIB}/CLAUDE.md", "DotNet/Lib/CLAUDE.md")
                .File($"{LIB}/DotNetExtensions.csproj", "DotNet/Lib/DotNetExtensions.csproj");

            foreach (var file in new[]
            {
                "DomainAbstraction/Entity/AbstractEntity.cs",
                "DomainAbstraction/Entity/AbstractAggregateRoot.cs",
                "DomainAbstraction/Entity/IAggregateRoot.cs",
                "DomainAbstraction/Enumeration/AbstractEnumeration.cs",
                "DomainAbstraction/Identity/AbstractGuid.cs",
                "DomainAbstraction/Event/AbstractEventBase.cs",
                "DomainAbstraction/Event/Cqrs/AbstractCommandEvent.cs",
                "DomainAbstraction/Event/Cqrs/AbstractCommandEventHandler.cs",
                "DomainAbstraction/Event/Cqrs/AbstractQueryEvent.cs",
                "DomainAbstraction/Event/Cqrs/AbstractQueryEventHandler.cs",
                "DomainAbstraction/Event/Domain/AbstractDomainEvent.cs",
                "DomainAbstraction/Event/Domain/AbstractDomainEventHandler.cs",
                "DomainAbstraction/Exception/DomainException.cs",
                "DomainAbstraction/Exception/AggregateNotFoundException.cs",
                "DomainAbstraction/Repository/IRepository.cs",
                "DomainAbstraction/Repository/AbstractRepository.cs",
                "Mediator/Cqrs/ICommandEvent.cs",
                "Mediator/Cqrs/ICommandEventHandler.cs",
                "Mediator/Cqrs/IQueryEvent.cs",
                "Mediator/Cqrs/IQueryEventHandler.cs",
                "Mediator/Cqrs/ICqrsEventPublisher.cs",
                "Mediator/Cqrs/CqrsEventPublisher.cs",
                "Mediator/Domain/IDomainEvent.cs",
                "Mediator/Domain/IDomainEventHandler.cs",
                "Mediator/Domain/IDomainEventPublisher.cs",
                "Mediator/Domain/DomainEventPublisher.cs",
                "Mediator/DiRegisterHelper/DiRegisterHelper.cs",
                "Mediator/DiRegisterHelper/CqrsMediatorServiceCollectionExtensions.cs",
                "Pagination/IPaginableQuery.cs",
                "Pagination/QueryablePaginationExtensions.cs",
                "LinqExtensions/LinqExtensions.cs"
            })
            {
                _ = plan.File($"{LIB}/{file}", $"DotNet/Lib/{file}");
            }
        }

        private static void PlanCore(PlanBuilder plan, GenerationOptions options, ProjectNames names)
        {
            var core = $"src/{names.Core}";

            _ = plan
                .File($"{core}/CLAUDE.md", "Common/Core/CLAUDE.md", notes: "Core")
                .File($"{core}/{names.Core}.csproj", "DotNet/Core/Core.csproj")
                .File($"{core}/CoreAssembly.cs", "DotNet/Core/CoreAssembly.cs")
                .File($"{core}/Component/CLAUDE.md", "Common/Component/CLAUDE.md")
                .File($"{core}/Port/CLAUDE.md", "Common/Port/CLAUDE.md", notes: "Port")
                .File(SourcePath(core, "Port/Clock/IClock.cs", options), "DotNet/Core/Port/Clock/IClock.cs")
                .File($"{core}/SharedKernel/CLAUDE.md", "Common/SharedKernel/CLAUDE.md", notes: "SharedKernel")
                .Content($"{core}/SharedKernel/ValueObject/{GIT_KEEP}", string.Empty);

            foreach (var component in GetAllComponents(options))
            {
                var componentFolder = $"{core}/Component/{component}Component";
                var componentValues = ComponentValues(component);

                _ = component == SampleName(options) && options.IncludeSample
                    ? plan.File($"{componentFolder}/CLAUDE.md", "DotNet/Sample/NoteCard.md")
                    : plan.File($"{componentFolder}/CLAUDE.md", "Common/Component/ComponentCard.md", extraValues: componentValues);

                _ = plan
                    .File($"{componentFolder}/Application/CLAUDE.md", "Common/Component/Application.md", notes: "Application", extraValues: componentValues)
                    .File($"{componentFolder}/Domain/CLAUDE.md", "Common/Component/Domain.md", notes: "Domain", extraValues: componentValues);
            }

            if (options.IncludeSample)
            {
                var sample = SourcePath(core, "Component/NoteComponent", options);
                var sharedSample = SourcePath(core, "SharedKernel/Component/NoteComponent", options);

                _ = plan
                    .File(SourcePath(sharedSample, "NoteAggregate/NoteId.cs", options), "DotNet/Sample/SharedKernel/NoteId.cs")
                    .File(SourcePath(sharedSample, "DomainEvent/NoteCreatedDomainEvent.cs", options), "DotNet/Sample/SharedKernel/NoteCreatedDomainEvent.cs")
                    .File(SourcePath(sample, "Domain/NoteAggregate/Note.cs", options), "DotNet/Sample/Domain/Note.cs")
                    .File(SourcePath(sample, "Application/Repository/INoteRepository.cs", options), "DotNet/Sample/Application/INoteRepository.cs")
                    .File(SourcePath(sample, "Application/Query/INoteQuery.cs", options), "DotNet/Sample/Application/INoteQuery.cs")
                    .File(SourcePath(sample, "Application/Command/CreateNote/CreateNoteCommand.cs", options), "DotNet/Sample/Application/CreateNoteCommand.cs")
                    .File(SourcePath(sample, "Application/Command/CreateNote/CreateNoteCommandResult.cs", options), "DotNet/Sample/Application/CreateNoteCommandResult.cs")
                    .File(SourcePath(sample, "Application/Command/CreateNote/CreateNoteCommandHandler.cs", options), "DotNet/Sample/Application/CreateNoteCommandHandler.cs")
                    .File(SourcePath(sample, "Application/Query/GetNote/GetNoteQuery.cs", options), "DotNet/Sample/Application/GetNoteQuery.cs")
                    .File(SourcePath(sample, "Application/Query/GetNote/GetNoteQueryResult.cs", options), "DotNet/Sample/Application/GetNoteQueryResult.cs")
                    .File(SourcePath(sample, "Application/Query/GetNote/GetNoteQueryHandler.cs", options), "DotNet/Sample/Application/GetNoteQueryHandler.cs")
                    .File(SourcePath(sample, "Application/Listener/NoteCreatedListener.cs", options), "DotNet/Sample/Application/NoteCreatedListener.cs")
                    .File(SourcePath(core, "Port/Notification/INotifier.cs", options), "DotNet/Sample/Port/INotifier.cs");
            }

            // Folders of the user components: kept in git with an empty .gitkeep until real code exists.
            foreach (var component in options.Components)
            {
                var componentFolder = $"{core}/Component/{component}Component";

                foreach (var folder in new[] { "Application/Command", "Application/Query", "Application/Listener", "Application/Repository", "Domain" })
                {
                    _ = plan.Content($"{componentFolder}/{folder}/{GIT_KEEP}", string.Empty);
                }

                _ = plan.Content($"{core}/SharedKernel/Component/{component}Component/{GIT_KEEP}", string.Empty);
            }
        }

        private static void PlanInfrastructure(PlanBuilder plan, GenerationOptions options, ProjectNames names)
        {
            var infrastructure = $"src/{names.Infrastructure}";

            _ = plan
                .File($"{infrastructure}/CLAUDE.md", "Common/Infrastructure/CLAUDE.md", notes: "Infrastructure")
                .File($"{infrastructure}/{names.Infrastructure}.csproj", "DotNet/Infrastructure/Infrastructure.csproj")
                .File($"{infrastructure}/InfrastructureServiceCollectionExtensions.cs", "DotNet/Infrastructure/InfrastructureServiceCollectionExtensions.cs")
                .File(SourcePath(infrastructure, "Clock/System/SystemClockAdapter.cs", options), "DotNet/Infrastructure/Clock/SystemClockAdapter.cs");

            if (options.IncludeSample)
            {
                var persistence = SourcePath(infrastructure, "Persistence/InMemory/Component/NoteComponent/NoteAggregate", options);

                _ = plan
                    .File(SourcePath(persistence, "InMemoryNoteStore.cs", options), "DotNet/Sample/Infrastructure/InMemoryNoteStore.cs")
                    .File(SourcePath(persistence, "InMemoryNoteRepository.cs", options), "DotNet/Sample/Infrastructure/InMemoryNoteRepository.cs")
                    .File(SourcePath(persistence, "InMemoryNoteQuery.cs", options), "DotNet/Sample/Infrastructure/InMemoryNoteQuery.cs")
                    .File(SourcePath(infrastructure, "Notification/Log/LogNotifierAdapter.cs", options), "DotNet/Sample/Infrastructure/LogNotifierAdapter.cs");
            }
        }

        private static void PlanUserInterfaces(PlanBuilder plan, GenerationOptions options, ProjectNames names)
        {
            _ = plan.File("src/user-interface/CLAUDE.md", "Common/UserInterface/CLAUDE.md", notes: "UserInterface");

            if (options.HasUserInterface(UserInterfaceKind.WebApi))
            {
                var api = $"src/user-interface/{names.WebApi}";

                _ = plan
                    .File($"{api}/{names.WebApi}.csproj", "DotNet/WebApi/WebApi.csproj")
                    .File($"{api}/Program.cs", "DotNet/WebApi/Program.cs")
                    .File($"{api}/appsettings.json", "DotNet/WebApi/appsettings.json")
                    .File($"{api}/Properties/launchSettings.json", "DotNet/WebApi/launchSettings.json");

                _ = options.IncludeSample
                    ? plan.File(SourcePath(api, "Controllers/NoteComponent/NoteController.cs", options), "DotNet/Sample/WebApi/NoteController.cs")
                    : plan.Content($"{api}/Controllers/{GIT_KEEP}", string.Empty);
            }

            if (options.HasUserInterface(UserInterfaceKind.Cli))
            {
                var cli = $"src/user-interface/{names.Cli}";

                _ = plan
                    .File($"{cli}/{names.Cli}.csproj", "DotNet/Cli/Cli.csproj")
                    .File($"{cli}/Program.cs", "DotNet/Cli/Program.cs")
                    .File($"{cli}/ICliCommand.cs", "DotNet/Cli/ICliCommand.cs")
                    .File(SourcePath(cli, "Commands/InfoCliCommand.cs", options), "DotNet/Cli/InfoCliCommand.cs");

                if (options.IncludeSample)
                {
                    _ = plan.File(SourcePath(cli, "Commands/NoteComponent/CreateNoteCliCommand.cs", options), "DotNet/Sample/Cli/CreateNoteCliCommand.cs");
                }
            }
        }

        private static void PlanTests(PlanBuilder plan, GenerationOptions options, ProjectNames names)
        {
            var coreTests = $"tests/{names.CoreTests}";
            var architectureTests = $"tests/{names.ArchitectureTests}";

            _ = plan
                .File("tests/CLAUDE.md", "Common/Tests/CLAUDE.md", notes: "Tests")
                .File($"{coreTests}/{names.CoreTests}.csproj", "DotNet/Tests/CoreTests.csproj")
                .File($"{coreTests}/CoreAssemblyTest.cs", "DotNet/Tests/CoreAssemblyTest.cs")
                .File(SourcePath(coreTests, "Fakes/FakeClock.cs", options), "DotNet/Tests/FakeClock.cs")
                .File($"{architectureTests}/{names.ArchitectureTests}.csproj", "DotNet/Tests/ArchitectureTests.csproj")
                .File($"{architectureTests}/ArchitectureTest.cs", "DotNet/Tests/ArchitectureTest.cs");

            if (options.IncludeSample)
            {
                _ = plan
                    .File(SourcePath(coreTests, "Fakes/FakeNoteRepository.cs", options), "DotNet/Sample/Tests/FakeNoteRepository.cs")
                    .File(SourcePath(coreTests, "Component/NoteComponent/Domain/NoteTest.cs", options), "DotNet/Sample/Tests/NoteTest.cs")
                    .File(SourcePath(coreTests, "Component/NoteComponent/Application/CreateNoteCommandHandlerTest.cs", options), "DotNet/Sample/Tests/CreateNoteCommandHandlerTest.cs");
            }

            foreach (var component in options.Components)
            {
                _ = plan.Content($"{coreTests}/Component/{component}Component/{GIT_KEEP}", string.Empty);
            }
        }

        private static IReadOnlyList<SolutionProject> GetSolutionProjects(GenerationOptions options, ProjectNames names)
        {
            var projects = new List<SolutionProject>
            {
                new("DotNetExtensions", "../lib/DotNetExtensions/DotNetExtensions.csproj", "lib"),
                new(names.Core, $"{names.Core}/{names.Core}.csproj", "src"),
                new(names.Infrastructure, $"{names.Infrastructure}/{names.Infrastructure}.csproj", "src")
            };

            if (options.HasUserInterface(UserInterfaceKind.WebApi))
            {
                projects.Add(new(names.WebApi, $"user-interface/{names.WebApi}/{names.WebApi}.csproj", "user-interface"));
            }

            if (options.HasUserInterface(UserInterfaceKind.Cli))
            {
                projects.Add(new(names.Cli, $"user-interface/{names.Cli}/{names.Cli}.csproj", "user-interface"));
            }

            projects.Add(new(names.CoreTests, $"../tests/{names.CoreTests}/{names.CoreTests}.csproj", "tests"));
            projects.Add(new(names.ArchitectureTests, $"../tests/{names.ArchitectureTests}/{names.ArchitectureTests}.csproj", "tests"));

            return projects;
        }

        private static string SampleName(GenerationOptions options)
            => CodeNames.GetValues(options.CodeLanguage)["Code_Note"];

        private static IEnumerable<string> GetAllComponents(GenerationOptions options)
            => options.IncludeSample
                ? options.Components.Where(component => component != SampleName(options)).Prepend(SampleName(options))
                : options.Components;

        private static IReadOnlyDictionary<string, string> ComponentValues(string component)
            => new Dictionary<string, string> { ["ComponentName"] = component };

        private Dictionary<string, string> BuildValues(GenerationOptions options, ProjectNames names)
        {
            var values = new Dictionary<string, string>
            {
                ["ProjectName"] = names.Project,
                ["ComponentName"] = "<Nome>",
                ["CorePath"] = $"src/{names.Core}",
                ["InfrastructurePath"] = $"src/{names.Infrastructure}",
                ["UserInterfacePath"] = "src/user-interface",
                ["TestsPath"] = "tests",
                ["ImportKeyword"] = "`using`",
                ["ImportVerb"] = "importa (`using`)",
                ["Date"] = DateTime.Today.ToString("yyyy-MM-dd"),
                ["StackNotes"] = string.Empty,
                ["DiAbstractionsVersion"] = PackageVersions.DI_ABSTRACTIONS,
                ["DiVersion"] = PackageVersions.DI,
                ["LoggingAbstractionsVersion"] = PackageVersions.LOGGING_ABSTRACTIONS,
                ["LoggingConsoleVersion"] = PackageVersions.LOGGING_CONSOLE,
                ["SwashbuckleVersion"] = PackageVersions.SWASHBUCKLE,
                ["TestSdkVersion"] = PackageVersions.TEST_SDK,
                ["MsTestVersion"] = PackageVersions.MSTEST,
                ["CoverletVersion"] = PackageVersions.COVERLET,
                ["NetArchTestVersion"] = PackageVersions.NET_ARCH_TEST,
                ["MediatRVersion"] = PackageVersions.MEDIATR,
                ["EntityFrameworkCoreVersion"] = PackageVersions.ENTITY_FRAMEWORK_CORE,
                ["ScrutorVersion"] = PackageVersions.SCRUTOR,
                ["InfrastructureUsings"] = BuildInfrastructureUsings(options, names),
                ["InfrastructureRegistrations"] = BuildInfrastructureRegistrations(options),
                ["CliCommandRegistrations"] = BuildCliRegistrations(options, names)
            };

            foreach (var (key, value) in ProfileDocumentation.GetValues(options, names.CoreTests, names.ArchitectureTests, names.Infrastructure, names.Core))
            {
                values[key] = value;
            }

            foreach (var (key, value) in LocalizationValues.Build(options))
            {
                values[key] = value;
            }

            foreach (var (key, value) in GuardrailPlan.BuildValues(options, $"src/{names.Project}.sln"))
            {
                values[key] = value;
            }

            foreach (var (key, value) in WorkflowPlan.BuildValues(options, $"src/{names.Project}.sln"))
            {
                values[key] = value;
            }

            var documentationPrefix = options.AiDocumentationLanguage == NaturalLanguage.English ? "English/" : string.Empty;
            values["Commands"] = TemplateRenderer.Render(_templates.Get($"{documentationPrefix}DotNet/Snippets/Commands.md"), values);
            values["VerifyCommands"] = TemplateRenderer.Render(_templates.Get($"{documentationPrefix}DotNet/Snippets/VerifyCommands.md"), values);

            return values;
        }

        private static string SourcePath(string root, string originalPath, GenerationOptions options)
            => $"{root}/{CodeNames.RenderPath(originalPath, options.CodeLanguage)}";

        private static string SourceNamespace(string root, string originalPath, GenerationOptions options)
            => $"{root}.{CodeNames.RenderPath(originalPath, options.CodeLanguage).Replace('/', '.')}";

        private static string BuildInfrastructureUsings(GenerationOptions options, ProjectNames names)
        {
            var usings = new List<string>
            {
                SourceNamespace(names.Core, "Port/Clock", options),
                SourceNamespace(names.Infrastructure, "Clock/System", options)
            };

            if (options.IncludeSample)
            {
                usings.AddRange(new[]
                {
                    SourceNamespace(names.Core, "Component/NoteComponent/Application/Query", options),
                    SourceNamespace(names.Core, "Component/NoteComponent/Application/Repository", options),
                    SourceNamespace(names.Core, "Port/Notification", options),
                    SourceNamespace(names.Infrastructure, "Notification/Log", options),
                    SourceNamespace(names.Infrastructure, "Persistence/InMemory/Component/NoteComponent/NoteAggregate", options)
                });
            }

            return string.Concat(usings.Select(namespaceName => $"using {namespaceName};{Environment.NewLine}"));
        }

        private static string BuildInfrastructureRegistrations(GenerationOptions options)
        {
            const string INDENT = "            ";
            var codeNames = CodeNames.GetValues(options.CodeLanguage);
            var services = codeNames["Code_services"];
            var lines = new List<string>
            {
                $"{INDENT}// Port.{codeNames["Code_Clock"]}",
                $"{INDENT}_ = {services}.AddSingleton<I{codeNames["Code_Clock"]}, {codeNames["Code_SystemClock"]}Adapter>();"
            };

            if (options.IncludeSample)
            {
                var persistenceComment = options.CommentsLanguage == NaturalLanguage.Italian
                    ? $"Persistenza di {codeNames["Code_Note"]}Component ({codeNames["Code_InMemory"]}: i dati si perdono al riavvio)"
                    : $"{codeNames["Code_Note"]}Component persistence ({codeNames["Code_InMemory"]}: data is lost on restart)";
                lines.AddRange(new[]
                {
                    string.Empty,
                    $"{INDENT}// Port.{codeNames["Code_Notification"]}",
                    $"{INDENT}_ = {services}.AddSingleton<I{codeNames["Code_Notifier"]}, {codeNames["Code_LogNotifier"]}Adapter>();",
                    string.Empty,
                    $"{INDENT}// {persistenceComment}",
                    $"{INDENT}_ = {services}.AddSingleton<{codeNames["Code_InMemoryNoteStore"]}>();",
                    $"{INDENT}_ = {services}.AddScoped<I{codeNames["Code_Note"]}Repository, {codeNames["Code_InMemoryNoteRepository"]}>();",
                    $"{INDENT}_ = {services}.AddScoped<I{codeNames["Code_Note"]}Query, {codeNames["Code_InMemoryNoteQuery"]}>();"
                });
            }

            return string.Join(Environment.NewLine, lines) + Environment.NewLine;
        }

        private static string BuildCliRegistrations(GenerationOptions options, ProjectNames names)
        {
            var codeNames = CodeNames.GetValues(options.CodeLanguage);
            var services = codeNames["Code_services"];
            var informationCommand = $"{names.Cli}.Commands.{codeNames["Code_Info"]}CliCommand";
            var lines = new List<string> { $"{services}.AddTransient<ICliCommand, {informationCommand}>();" };

            if (options.IncludeSample)
            {
                var createSampleCommand = $"{names.Cli}.Commands.{codeNames["Code_Note"]}Component.{codeNames["Code_CreateNote"]}CliCommand";
                lines.Add($"{services}.AddTransient<ICliCommand, {createSampleCommand}>();");
            }

            return string.Join(Environment.NewLine, lines);
        }

        private sealed record ProjectNames(string Project)
        {
            public string Core => $"{this.Project}.Core";
            public string Infrastructure => $"{this.Project}.Infrastructure";
            public string WebApi => $"{this.Project}.Web.Api";
            public string Cli => $"{this.Project}.Cli";
            public string CoreTests => $"{this.Project}.Core.Tests";
            public string ArchitectureTests => $"{this.Project}.Architecture.Tests";
        }
    }
}
