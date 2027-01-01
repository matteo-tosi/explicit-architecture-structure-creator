using {{ProjectName}}.Core.Port.{{Code_Clock}};

namespace {{ProjectName}}.Core.Tests.Fakes
{
    /// <summary>
    /// {{Comment_FakeClock}}
    /// </summary>
    internal sealed class {{Code_FakeClock}} : I{{Code_Clock}}
    {
        public DateTime {{Code_CurrentCoordinatedUniversalTime}} { get; set; } = new(2024, 1, 1, 9, 0, 0, DateTimeKind.Utc);
    }
}
