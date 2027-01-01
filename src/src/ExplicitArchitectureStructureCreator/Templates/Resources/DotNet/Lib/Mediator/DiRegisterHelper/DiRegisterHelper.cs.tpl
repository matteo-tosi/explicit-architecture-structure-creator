using DotNetExtensions.Mediator.Cqrs;
using DotNetExtensions.Mediator.Domain;
using MediatR;
using Microsoft.Extensions.DependencyInjection;

namespace DotNetExtensions.Mediator.DiRegisterHelper
{
    /// <summary>
    /// {{Comment_RegisterSingleHandler}}
    /// </summary>
    public static class DiRegisterHelper
    {
        public static IServiceCollection AddCommandEventHandler<TCommand, TCommandResult, TCommandHandler>(
            this IServiceCollection services)
            where TCommandHandler : class, IRequestHandler<TCommand, TCommandResult>, ICommandEventHandler<TCommand, TCommandResult>
            where TCommand : ICommandEvent<TCommandResult>
        {
            return services
                .AddTransient<TCommandHandler>()
                .AddTransient<IRequestHandler<TCommand, TCommandResult>>({{Code_serviceProvider}}
                    => {{Code_serviceProvider}}.GetRequiredService<TCommandHandler>());
        }

        public static IServiceCollection AddQueryEventHandler<TQuery, TQueryResult, TQueryHandler>(
            this IServiceCollection services)
            where TQueryHandler : class, IRequestHandler<TQuery, TQueryResult>, IQueryEventHandler<TQuery, TQueryResult>
            where TQuery : IQueryEvent<TQueryResult>
        {
            return services
                .AddTransient<TQueryHandler>()
                .AddTransient<IRequestHandler<TQuery, TQueryResult>>({{Code_serviceProvider}}
                    => {{Code_serviceProvider}}.GetRequiredService<TQueryHandler>());
        }

        public static IServiceCollection AddDomainEventHandler<TEvent, TEventHandler>(
            this IServiceCollection services)
            where TEventHandler : class, INotificationHandler<TEvent>, IDomainEventHandler<TEvent>
            where TEvent : IDomainEvent
        {
            return services
                .AddTransient<TEventHandler>()
                .AddTransient<INotificationHandler<TEvent>>({{Code_serviceProvider}}
                    => {{Code_serviceProvider}}.GetRequiredService<TEventHandler>());
        }
    }
}
