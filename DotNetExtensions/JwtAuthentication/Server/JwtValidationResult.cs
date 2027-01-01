namespace DotNetExtensions.JwtAuthentication.Server
{
    public sealed class JwtValidationResult
    {
        public bool IsValid { get; set; }
        public List<string> RoleList { get; set; } = [];
    }
}
