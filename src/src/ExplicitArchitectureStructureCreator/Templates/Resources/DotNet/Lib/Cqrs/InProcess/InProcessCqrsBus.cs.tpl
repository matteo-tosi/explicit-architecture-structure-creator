using System.Reflection;
using System.Runtime.ExceptionServices;
using DotNetExtensions.DomainAbstraction.Event;
using Microsoft.Extensions.DependencyInjection;

namespace DotNetExtensions.Cqrs.InProcess
{
    /// <summary>
    /// {{Comment_InProcessBus}}
    /// </summary>
    internal sealed class InProcessCqrsBus : ICqrsBus, IDomainEventPublisher
    {
        private const string {{Code_HandleMethod}} = "HandleAsync";
        private readonly IServiceProvider _{{Code_serviceProvider}};
        public InProcessCqrsBus(IServiceProvider serviceProvider)
        {
            _{{Code_serviceProvider}} = serviceProvider;
        }
        public Task<TResult> SendAsync<TResult>(ICommand<TResult> command, CancellationToken cancellationToken = default)
        {
            ArgumentNullException.ThrowIfNull(command);
            var {{Code_handlerType}} = typeof(ICommandHandler<,>).MakeGenericType(command.GetType(), typeof(TResult));
            return (Task<TResult>)this.{{Code_Invoke}}({{Code_handlerType}}, this.{{Code_GetHandler}}({{Code_handlerType}}, command.GetType()), command, cancellationToken);
        }
        public Task<TResult> AskAsync<TResult>(IQuery<TResult> query, CancellationToken cancellationToken = default)
        {
            ArgumentNullException.ThrowIfNull(query);
            var {{Code_handlerType}} = typeof(IQueryHandler<,>).MakeGenericType(query.GetType(), typeof(TResult));
            return (Task<TResult>)this.{{Code_Invoke}}({{Code_handlerType}}, this.{{Code_GetHandler}}({{Code_handlerType}}, query.GetType()), query, cancellationToken);
        }
        public async Task PublishAsync(IEnumerable<IDomainEvent> domainEvents, CancellationToken cancellationToken = default)
        {
            foreach (var {{Code_domainEvent}} in domainEvents.ToList())
            {
                var {{Code_handlerType}} = typeof(IDomainEventHandler<>).MakeGenericType({{Code_domainEvent}}.GetType());
                foreach (var {{Code_handler}} in _{{Code_serviceProvider}}.GetServices({{Code_handlerType}}))
                {
                    await this.{{Code_Invoke}}({{Code_handlerType}}, {{Code_handler}}!, {{Code_domainEvent}}, cancellationToken);
                }
            }
        }
        private object {{Code_GetHandler}}(Type {{Code_handlerType}}, Type {{Code_messageType}})
            => _{{Code_serviceProvider}}.GetService({{Code_handlerType}})
                ?? throw new InvalidOperationException($"{{Message_HandlerNotRegistered}}");
        private Task {{Code_Invoke}}(Type {{Code_handlerType}}, object {{Code_handler}}, object {{Code_message}}, CancellationToken {{Code_cancellationToken}})
        {
            try
            {
                return (Task){{Code_handlerType}}.GetMethod({{Code_HandleMethod}})!.Invoke({{Code_handler}}, new[] { {{Code_message}}, {{Code_cancellationToken}} })!;
            }
            catch (TargetInvocationException {{Code_exception}}) when ({{Code_exception}}.InnerException != null)
            {
                ExceptionDispatchInfo.Capture({{Code_exception}}.InnerException).Throw();
                throw;
            }
        }
    }
}
