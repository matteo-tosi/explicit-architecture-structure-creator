namespace {{ProjectName}}.Core.Port.{{Code_Notification}}
{
    /// <summary>
    /// {{Comment_Notifier}}
    /// </summary>
    public interface I{{Code_Notifier}}
    {
        Task {{Code_NotifyAsync}}(string {{Code_message}}, CancellationToken {{Code_cancellationToken}} = default);
    }
}
