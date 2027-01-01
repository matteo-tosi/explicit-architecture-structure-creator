using DotNetExtension.Mediator.Domain;
using DotNetExtensions.Mediator.Cqrs;
using MediatR;
using Microsoft.Extensions.DependencyInjection;

namespace DotNetExtensions.Mediator.DiRegisterHelper
{
    public static class DiRegisterHelper
    {
        public static IServiceCollection AddCommandEventHandler<TCommand, TCommandResult, TCommandHandler>(
            this IServiceCollection services)
            where TCommandHandler : class, IRequestHandler<TCommand, TCommandResult>, ICommandEventHandler<TCommand, TCommandResult>
            where TCommand : ICommandEvent<TCommandResult>
        {
            _ = services
                .AddTransient<TCommandHandler>();

            return services
                .AddTransient<IRequestHandler<TCommand, TCommandResult>>(sp
                    => sp.GetRequiredService<TCommandHandler>());
        }

        public static IServiceCollection AddQueryEventHandler<TQuery, TQueryResult, TQueryHandler>(
            this IServiceCollection services)
            where TQueryHandler : class, IRequestHandler<TQuery, TQueryResult>, IQueryEventHandler<TQuery, TQueryResult>
            where TQuery : IQueryEvent<TQueryResult>
        {
            return services
                .AddTransient<TQueryHandler>()
                .AddTransient<IRequestHandler<TQuery, TQueryResult>>(sp
                    => sp.GetRequiredService<TQueryHandler>());
        }

        public static IServiceCollection AddDomainEventHandler<TEvent, TEventHandler>(
            this IServiceCollection services
        )
            where TEventHandler : class, INotificationHandler<TEvent>, IDomainEventHandler<TEvent>
            where TEvent : IDomainEvent
        {
            return services
                .AddTransient<TEventHandler>()
                .AddTransient<INotificationHandler<TEvent>>(sp => sp.GetRequiredService<TEventHandler>());
        }
    }
}
