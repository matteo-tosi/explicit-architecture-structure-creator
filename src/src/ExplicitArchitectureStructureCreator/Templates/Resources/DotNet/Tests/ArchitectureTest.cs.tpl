using System.Reflection;
using NetArchTest.Rules;
using {{ProjectName}}.Core;
using {{Code_ArchitectureResult}} = NetArchTest.Rules.TestResult;

namespace {{ProjectName}}.Architecture.Tests
{
    /// <summary>
    /// {{Comment_ArchitectureTest}}
    /// </summary>
    [TestClass]
    public sealed class ArchitectureTest
    {
        private const string {{Code_RootNamespace}} = "{{ProjectName}}";
        private const string {{Code_CoreNamespace}} = {{Code_RootNamespace}} + ".Core";
        private const string {{Code_ComponentNamespace}} = {{Code_CoreNamespace}} + ".Component";
        private const string {{Code_PortNamespace}} = {{Code_CoreNamespace}} + ".Port";
        private const string {{Code_SharedKernelNamespace}} = {{Code_CoreNamespace}} + ".SharedKernel";
        private const string {{Code_InfrastructureNamespace}} = {{Code_RootNamespace}} + ".Infrastructure";
        private const string {{Code_ComponentSuffix}} = "Component";
        private static readonly string[] _{{Code_userInterfaceNamespaces}} = { {{Code_RootNamespace}} + ".Web", {{Code_RootNamespace}} + ".Cli" };
        private static readonly string[] _{{Code_forbiddenFrameworksInCore}} =
        {
            "Microsoft.AspNetCore", "Microsoft.EntityFrameworkCore", "Microsoft.Extensions", "System.Net.Http", "System.Data"
        };
        private static Assembly {{Code_CoreAssemblyUnderTest}} => CoreAssembly.Assembly;

        [TestMethod]
        public void {{Code_CoreDependencyTest}}()
        {
            var {{Code_result}} = Types.InAssembly({{Code_CoreAssemblyUnderTest}}).ShouldNot()
                .HaveDependencyOnAny(_{{Code_userInterfaceNamespaces}}.Append({{Code_InfrastructureNamespace}}).ToArray()).GetResult();
            {{Code_AssertSuccessful}}({{Code_result}}, "{{Message_CoreDependencies}}");
        }
        [TestMethod]
        public void {{Code_CoreFrameworkTest}}()
        {
            var {{Code_result}} = Types.InAssembly({{Code_CoreAssemblyUnderTest}}).ShouldNot()
                .HaveDependencyOnAny(_{{Code_forbiddenFrameworksInCore}}).GetResult();
            {{Code_AssertSuccessful}}({{Code_result}}, "{{Message_CoreFrameworks}}");
        }
        [TestMethod]
        public void {{Code_CoreReferenceTest}}()
        {
            var {{Code_references}} = {{Code_CoreAssemblyUnderTest}}.GetReferencedAssemblies()
                .Select({{Code_reference}} => {{Code_reference}}.Name ?? string.Empty)
                .Where({{Code_name}} => _{{Code_forbiddenFrameworksInCore}}.Any({{Code_forbidden}} => {{Code_name}}.StartsWith({{Code_forbidden}}, StringComparison.Ordinal))).ToList();
            Assert.AreEqual(0, {{Code_references}}.Count, "{{Message_CoreReferences}}" + string.Join(", ", {{Code_references}}));
        }
        [TestMethod]
        public void {{Code_SharedKernelDependencyTest}}()
        {
            var {{Code_result}} = Types.InAssembly({{Code_CoreAssemblyUnderTest}}).That().ResideInNamespace({{Code_SharedKernelNamespace}})
                .ShouldNot().HaveDependencyOnAny({{Code_ComponentNamespace}}, {{Code_PortNamespace}}).GetResult();
            {{Code_AssertSuccessful}}({{Code_result}}, "{{Message_SharedKernelDependencies}}");
        }
        [TestMethod]
        public void {{Code_PortDependencyTest}}()
        {
            var {{Code_result}} = Types.InAssembly({{Code_CoreAssemblyUnderTest}}).That().ResideInNamespace({{Code_PortNamespace}})
                .ShouldNot().HaveDependencyOn({{Code_ComponentNamespace}}).GetResult();
            {{Code_AssertSuccessful}}({{Code_result}}, "{{Message_PortDependencies}}");
        }
        [TestMethod]
        public void {{Code_ComponentDependencyTest}}()
        {
            var {{Code_violations}} = new List<string>();
            foreach (var {{Code_component}} in {{Code_GetComponentNamespaces}}())
            {
                var {{Code_otherComponents}} = {{Code_GetComponentNamespaces}}().Where({{Code_other}} => {{Code_other}} != {{Code_component}}).ToArray();
                if ({{Code_otherComponents}}.Length == 0)
                {
                    continue;
                }
                var {{Code_result}} = Types.InAssembly({{Code_CoreAssemblyUnderTest}}).That().ResideInNamespace({{Code_component}})
                    .ShouldNot().HaveDependencyOnAny({{Code_otherComponents}}).GetResult();
                {{Code_violations}}.AddRange({{Code_result}}.FailingTypeNames ?? Enumerable.Empty<string>());
            }
            Assert.AreEqual(0, {{Code_violations}}.Count, "{{Message_ComponentDependencies}}" + string.Join(", ", {{Code_violations}}));
        }
        [TestMethod]
        public void {{Code_DomainDependencyTest}}()
        {
            var {{Code_violations}} = new List<string>();
            foreach (var {{Code_component}} in {{Code_GetComponentNamespaces}}())
            {
                var {{Code_result}} = Types.InAssembly({{Code_CoreAssemblyUnderTest}}).That().ResideInNamespace({{Code_component}} + ".Domain")
                    .ShouldNot().HaveDependencyOnAny({{Code_component}} + ".Application", {{Code_PortNamespace}}).GetResult();
                {{Code_violations}}.AddRange({{Code_result}}.FailingTypeNames ?? Enumerable.Empty<string>());
            }
            Assert.AreEqual(0, {{Code_violations}}.Count, "{{Message_DomainDependencies}}" + string.Join(", ", {{Code_violations}}));
        }
        [TestMethod]
        public void {{Code_CommandHandlerNamingTest}}()
            => {{Code_AssertNaming}}(typeof(DotNetExtensions.Mediator.Cqrs.ICommandEventHandler<,>), "CommandHandler");
        [TestMethod]
        public void {{Code_QueryHandlerNamingTest}}()
            => {{Code_AssertNaming}}(typeof(DotNetExtensions.Mediator.Cqrs.IQueryEventHandler<,>), "QueryHandler");
        [TestMethod]
        public void {{Code_ListenerNamingTest}}()
            => {{Code_AssertNaming}}(typeof(DotNetExtensions.Mediator.Domain.IDomainEventHandler<>), "Listener");
        [TestMethod]
        public void {{Code_CommandNamingTest}}()
            => {{Code_AssertNaming}}(typeof(DotNetExtensions.Mediator.Cqrs.ICommandEvent<>), "Command");
        [TestMethod]
        public void {{Code_QueryNamingTest}}()
            => {{Code_AssertNaming}}(typeof(DotNetExtensions.Mediator.Cqrs.IQueryEvent<>), "Query");
        [TestMethod]
        public void {{Code_DomainEventNamingTest}}()
        {
            var {{Code_events}} = {{Code_CoreAssemblyUnderTest}}.GetTypes()
                .Where({{Code_type}} => !{{Code_type}}.IsAbstract && typeof(DotNetExtensions.Mediator.Domain.IDomainEvent).IsAssignableFrom({{Code_type}})).ToList();
            var {{Code_wrongName}} = {{Code_events}}.Where({{Code_type}} => !{{Code_type}}.Name.EndsWith("DomainEvent", StringComparison.Ordinal)).Select({{Code_type}} => {{Code_type}}.FullName);
            var {{Code_wrongPlace}} = {{Code_events}}.Where({{Code_type}} => !({{Code_type}}.Namespace ?? string.Empty).StartsWith({{Code_SharedKernelNamespace}}, StringComparison.Ordinal)).Select({{Code_type}} => {{Code_type}}.FullName);
            Assert.AreEqual(0, {{Code_wrongName}}.Count(), "{{Message_DomainEventSuffix}}" + string.Join(", ", {{Code_wrongName}}));
            Assert.AreEqual(0, {{Code_wrongPlace}}.Count(), "{{Message_DomainEventLocation}}" + string.Join(", ", {{Code_wrongPlace}}));
        }
        [TestMethod]
        public void {{Code_CoreCohesionTest}}()
        {
            var {{Code_forbidden}} = new[] { "Utils", "Util", "Helper", "Helpers", "Common", "Commons", "Misc" };
            var {{Code_offending}} = {{Code_CoreAssemblyUnderTest}}.GetTypes()
                .Where({{Code_type}} => ({{Code_type}}.Namespace ?? string.Empty).Split('.').Any({{Code_part}} => {{Code_forbidden}}.Contains({{Code_part}})))
                .Select({{Code_type}} => {{Code_type}}.FullName).ToList();
            Assert.AreEqual(0, {{Code_offending}}.Count, "{{Message_Cohesion}}" + string.Join(", ", {{Code_offending}}));
        }
        private static IReadOnlyList<string> {{Code_GetComponentNamespaces}}()
            => {{Code_CoreAssemblyUnderTest}}.GetTypes().Select({{Code_type}} => {{Code_type}}.Namespace ?? string.Empty)
                .Where({{Code_namespaceName}} => {{Code_namespaceName}}.StartsWith({{Code_ComponentNamespace}} + ".", StringComparison.Ordinal))
                .Select({{Code_namespaceName}} => {{Code_namespaceName}}.Split('.')[{{Code_ComponentNamespace}}.Split('.').Length])
                .Where({{Code_name}} => {{Code_name}}.EndsWith({{Code_ComponentSuffix}}, StringComparison.Ordinal)).Distinct()
                .Select({{Code_name}} => $"{ {{Code_ComponentNamespace}} }.{ {{Code_name}} }").ToList();
        private static void {{Code_AssertNaming}}(Type {{Code_openGenericInterface}}, string {{Code_suffix}})
        {
            var {{Code_offending}} = {{Code_CoreAssemblyUnderTest}}.GetTypes()
                .Where({{Code_type}} => {{Code_type}} is { IsClass: true, IsAbstract: false })
                .Where({{Code_type}} => {{Code_type}}.GetInterfaces().Any({{Code_interfaceType}} => {{Code_interfaceType}}.IsGenericType && {{Code_interfaceType}}.GetGenericTypeDefinition() == {{Code_openGenericInterface}}))
                .Where({{Code_type}} => !{{Code_type}}.Name.EndsWith({{Code_suffix}}, StringComparison.Ordinal))
                .Select({{Code_type}} => {{Code_type}}.FullName).ToList();
            Assert.AreEqual(0, {{Code_offending}}.Count, $"{{Message_TypeSuffix}}");
        }
        private static void {{Code_AssertSuccessful}}({{Code_ArchitectureResult}} {{Code_result}}, string {{Code_message}})
            => Assert.IsTrue({{Code_result}}.IsSuccessful, {{Code_message}} + "{{Message_Violations}}" + string.Join(", ", {{Code_result}}.FailingTypeNames ?? Enumerable.Empty<string>()));
    }
}
