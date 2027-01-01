using {{ProjectName}}.Core.Port.{{Code_Notification}};
using Microsoft.Extensions.Logging;

namespace {{ProjectName}}.Infrastructure.{{Code_Notification}}.{{Code_Log}}
{
    /// <summary>
    /// {{Comment_LogNotifier}}
    /// </summary>
    internal sealed class {{Code_LogNotifier}}Adapter : I{{Code_Notifier}}
    {
        private readonly ILogger<{{Code_LogNotifier}}Adapter> _{{Code_logger}};
        public {{Code_LogNotifier}}Adapter(ILogger<{{Code_LogNotifier}}Adapter> {{Code_logger}})
        {
            _{{Code_logger}} = {{Code_logger}};
        }
        public Task {{Code_NotifyAsync}}(string {{Code_message}}, CancellationToken {{Code_cancellationToken}} = default)
        {
            _{{Code_logger}}.LogInformation("{{Message_NotificationLogTemplate}}", {{Code_message}});
            return Task.CompletedTask;
        }
    }
}
