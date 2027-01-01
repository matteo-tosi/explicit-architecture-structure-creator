using {{ProjectName}}.Core.Port.{{Code_Clock}};

namespace {{ProjectName}}.Infrastructure.{{Code_Clock}}.{{Code_System}}
{
    /// <summary>
    /// {{Comment_SystemClock}}
    /// </summary>
    internal sealed class {{Code_SystemClock}}Adapter : I{{Code_Clock}}
    {
        public DateTime {{Code_CurrentCoordinatedUniversalTime}} => DateTime.UtcNow;
    }
}
