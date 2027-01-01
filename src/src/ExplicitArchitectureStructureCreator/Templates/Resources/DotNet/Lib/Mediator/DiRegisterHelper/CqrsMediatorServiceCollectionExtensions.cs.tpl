using System.Reflection;
using DotNetExtensions.Mediator.Cqrs;
using DotNetExtensions.Mediator.Domain;
using MediatR;
using Microsoft.Extensions.DependencyInjection;

namespace DotNetExtensions.Mediator.DiRegisterHelper
{
    public static class CqrsMediatorServiceCollectionExtensions
    {
        /// <summary>
        /// {{Comment_RegisterMediator}}
        /// </summary>
        public static IServiceCollection AddCqrsMediator(this IServiceCollection services, Assembly handlersAssembly)
        {
            _ = services.AddMediatR({{Code_configuration}} => {{Code_configuration}}.RegisterServicesFromAssembly(typeof(ICqrsEventPublisher).Assembly));

            _ = services.AddScoped<IDomainEventPublisher, DomainEventPublisher>();
            _ = services.AddScoped<ICqrsEventPublisher, CqrsEventPublisher>();

            _ = services.Scan({{Code_selector}} => {{Code_selector}}
                .FromAssemblies(handlersAssembly)
                .AddClasses({{Code_filter}} => {{Code_filter}}.AssignableTo(typeof(IDomainEventHandler<>)))
                .AsImplementedInterfaces()
                .WithScopedLifetime());

            _ = services.Scan({{Code_selector}} => {{Code_selector}}
                .FromAssemblies(handlersAssembly)
                .AddClasses({{Code_filter}} => {{Code_filter}}.AssignableTo(typeof(IQueryEventHandler<,>)))
                .AsImplementedInterfaces()
                .WithScopedLifetime());

            _ = services.Scan({{Code_selector}} => {{Code_selector}}
                .FromAssemblies(handlersAssembly)
                .AddClasses({{Code_filter}} => {{Code_filter}}.AssignableTo(typeof(ICommandEventHandler<,>)))
                .AsImplementedInterfaces()
                .WithScopedLifetime());

            return services;
        }
    }
}
