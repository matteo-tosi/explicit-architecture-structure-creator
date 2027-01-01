namespace DotNetExtensions.JwtAuthentication.Server
{
    public sealed class JwtTokenSettings
    {
        public required string Issuer { get; set; }
        public required string Audience { get; set; }
        public required string SymmetricSecurityKey { get; set; }
        public int ExpirationInMinutes { get; set; }
    }
}
