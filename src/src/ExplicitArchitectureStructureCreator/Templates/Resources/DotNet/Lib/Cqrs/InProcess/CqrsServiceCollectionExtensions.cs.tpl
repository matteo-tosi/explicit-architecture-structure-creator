using System.Reflection;
using Microsoft.Extensions.DependencyInjection;

namespace DotNetExtensions.Cqrs.InProcess
{
    public static class CqrsServiceCollectionExtensions
    {
        private static readonly Type[] _{{Code_handlerInterfaces}} =
        {
            typeof(ICommandHandler<,>), typeof(IQueryHandler<,>), typeof(IDomainEventHandler<>)
        };
        /// <summary>
        /// {{Comment_RegisterBus}}
        /// </summary>
        public static IServiceCollection AddCqrs(this IServiceCollection services, params Assembly[] assemblies)
        {
            _ = services.AddScoped<InProcessCqrsBus>();
            _ = services.AddScoped<ICqrsBus>({{Code_serviceProvider}} => {{Code_serviceProvider}}.GetRequiredService<InProcessCqrsBus>());
            _ = services.AddScoped<IDomainEventPublisher>({{Code_serviceProvider}} => {{Code_serviceProvider}}.GetRequiredService<InProcessCqrsBus>());
            var {{Code_handlerTypes}} = assemblies
                .SelectMany({{Code_assembly}} => {{Code_assembly}}.GetTypes())
                .Where({{Code_type}} => {{Code_type}} is { IsClass: true, IsAbstract: false, IsGenericTypeDefinition: false });
            foreach (var {{Code_handlerType}} in {{Code_handlerTypes}})
            {
                var {{Code_implementedHandlerInterfaces}} = {{Code_handlerType}}
                    .GetInterfaces()
                    .Where({{Code_type}} => {{Code_type}}.IsGenericType && _{{Code_handlerInterfaces}}.Contains({{Code_type}}.GetGenericTypeDefinition()));
                foreach (var {{Code_handlerInterface}} in {{Code_implementedHandlerInterfaces}})
                {
                    _ = services.AddScoped({{Code_handlerInterface}}, {{Code_handlerType}});
                }
            }
            return services;
        }
    }
}
