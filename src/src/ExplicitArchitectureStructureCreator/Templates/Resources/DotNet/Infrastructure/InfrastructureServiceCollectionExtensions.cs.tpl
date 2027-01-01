{{InfrastructureUsings}}using Microsoft.Extensions.DependencyInjection;

namespace {{ProjectName}}.Infrastructure
{
    /// <summary>
    /// {{Comment_InfrastructureRegistration}}
    /// </summary>
    public static class InfrastructureServiceCollectionExtensions
    {
        public static IServiceCollection AddInfrastructure(this IServiceCollection {{Code_services}})
        {
{{InfrastructureRegistrations}}
            return {{Code_services}};
        }
    }
}
