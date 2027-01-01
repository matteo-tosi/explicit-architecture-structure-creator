using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.WebUtilities;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.Tokens;
using System.Data;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;

namespace DotNetExtensions.JwtAuthentication.Server
{
    public sealed class JwtIdentityService<TUser>
        where TUser : IdentityUser, new()
    {
        private readonly SignInManager<TUser> _signInManager;
        private readonly ILogger<JwtIdentityService<TUser>> _logger;
        private readonly IOptions<JwtTokenSettings> _jwtTokenSettings;

        public JwtIdentityService(SignInManager<TUser> signInManager, ILogger<JwtIdentityService<TUser>> logger, IOptions<JwtTokenSettings> jwtTokenSettings)
        {
            _signInManager = signInManager;
            _logger = logger;
            _jwtTokenSettings = jwtTokenSettings;
        }

        /// <summary>
        /// Permette di caricare l'utente dallo storage in base alla mail, se possibile
        /// </summary>
        public async Task<TUser?> GetUserAsync(string email) =>
            await _signInManager.UserManager.FindByEmailAsync(email);

        /// <summary>
        /// Permette di creare l'utente passato e materializzarlo in db
        /// </summary>
        public async Task<IdentityResult> CreateUserAsync(TUser user, string password)
        {
            var result = await _signInManager.UserManager.CreateAsync(user, password);
            return result;
        }

        /// <summary>
        /// Permette di effettuare un check se l'email passata esiste tra gli utenti
        /// </summary>
        public async Task<bool> UserExistsAsync(string email, CancellationToken cancellationToken = default)
        {
            return await _signInManager.UserManager.Users
                .Where(x => x.Email == email)
                .AnyAsync(cancellationToken);
        }

        /// <summary>
        /// Peremtte di capire se l'utente ha il ruolo corrispondente
        /// </summary>
        public async Task<bool> IsInRoleAsync(string userId, string role, CancellationToken cancellationToken = default)
        {
            var user = await _signInManager.UserManager.Users
                .Where(u => u.Id == userId)
                .SingleOrDefaultAsync(cancellationToken);

            return user != null && await _signInManager.UserManager.IsInRoleAsync(user, role);
        }

        /// <summary>
        /// Permette di autenticare un utente mediante username e password
        /// </summary>
        public async Task<SignInResult> AuthenticateAsync(string userName, string password, bool isPersistent)
        {
            var result = await _signInManager.PasswordSignInAsync(userName, password, isPersistent: isPersistent, lockoutOnFailure: false);
            return result;
        }

        /// <summary>
        /// Permette di sloggare un utente
        /// </summary>
        public async Task SignOutAsync()
        {
            //TODO generare inserimento in blacklist (la momento non fa nulla)
            // Non è possibile rendere non autentico un jwt quindi occorre:
            // 1 - levarlo dal client
            // 2 - immetterlo in una blacklist se ancora valido
            // 3 - ridurre il tempo a 30 minuti al massimo
            // 4 - creare middleware che controlli blacklist (se presente 401) e assente si procede (meglio redis)
            return;
        }

        /// <summary>
        /// Permette di confermare l'indirizzo email dell'utente passato tramite il codice inviato
        /// </summary>
        public async Task<IdentityResult> ConfermUserEmailAsync(TUser user, string code)
        {
            var codeDecoded = Encoding.UTF8.GetString(WebEncoders.Base64UrlDecode(code));
            return await _signInManager.UserManager.ConfirmEmailAsync(user, codeDecoded);
        }

        /// <summary>
        /// Permette di sapere se la mail dell'utente è stata confermata o meno
        /// </summary>
        public async Task<bool> IsEmailConfirmedAsync(TUser user)
            => await _signInManager.UserManager.IsEmailConfirmedAsync(user);

        /// <summary>
        /// Permette di resettare la password dell'utente passato
        /// </summary>
        public async Task<IdentityResult> ResetUserPasswordAsync(TUser user, string newPassword, string resetToken)
        {
            var codeDecoded = Encoding.UTF8.GetString(WebEncoders.Base64UrlDecode(resetToken));
            return await _signInManager.UserManager.ResetPasswordAsync(user, codeDecoded, newPassword);
        }

        /// <summary>
        /// Permette di generare il token di reset password da usare per il reset
        /// </summary>
        public async Task<string?> GeneratePasswordResetTokenAsync(TUser user)
        {
            // For more information on how to enable account confirmation and password reset please
            // visit https://go.microsoft.com/fwlink/?LinkID=532713
            var resetToken = await _signInManager.UserManager.GeneratePasswordResetTokenAsync(user);

            if (resetToken == null)
            {
                return null;
            }

            return WebEncoders.Base64UrlEncode(Encoding.UTF8.GetBytes(resetToken));
        }

        /// <summary>
        /// Permette di generare il codice necessario per confermare l'indirizzo email
        /// </summary>
        public async Task<string?> GenerateEmailConfirmationTokenAsync(TUser user)
        {
            var emailCode = await _signInManager.UserManager.GenerateEmailConfirmationTokenAsync(user);

            if (emailCode == null)
            {
                return null;
            }

            return WebEncoders.Base64UrlEncode(Encoding.UTF8.GetBytes(emailCode));
        }

        /// <summary>
        /// Permette di creare il token jwt per l'utente corrente
        /// </summary>
        public string CreateJwtToken(TUser user, List<Claim>? customClaims = null)
        {
            var expiration = DateTime.UtcNow.AddMinutes(_jwtTokenSettings.Value.ExpirationInMinutes);

            var token = this.CreateJwtToken(
                this.CreateClaims(user, customClaims),
                this.CreateSigningCredentials(),
                expiration
            );

            var encodedToken = new JwtSecurityTokenHandler().WriteToken(token);

            _logger.LogInformation("JWT Token created");

            return encodedToken;
        }

        /// <summary>
        /// Permette di validare il token ricevuto, restituisce la lista dei ruoli
        /// </summary>
        public JwtValidationResult ValidateToken(string token)
        {
            if (token == null)
            {
                return new JwtValidationResult { IsValid = false, };
            }

            var tokenHandler = new JwtSecurityTokenHandler();

            _ = tokenHandler.ValidateToken(token,
                new TokenValidationParameters
                {
                    ValidateIssuerSigningKey = true,
                    IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_jwtTokenSettings.Value.SymmetricSecurityKey)),
                    ValidateIssuer = false,
                    ValidateAudience = false,

                    ClockSkew = TimeSpan.Zero
                }, out var validatedToken);

            if (validatedToken == null)
            {
                return new JwtValidationResult { IsValid = false, };
            }

            var jwtToken = (JwtSecurityToken)validatedToken;

            var roles = new List<string>();
            foreach (var claim in jwtToken.Claims)
            {
                if (!claim.Type.Equals("role", StringComparison.OrdinalIgnoreCase))
                {
                    continue;
                }

                roles.Add(claim.Value);
            }

            return
                new JwtValidationResult()
                {
                    IsValid = true,
                    RoleList = roles,
                };
        }

        private JwtSecurityToken CreateJwtToken(List<Claim> claims, SigningCredentials credentials,
            DateTime expiration) =>
            new(
                issuer: _jwtTokenSettings.Value.Issuer,
                audience: _jwtTokenSettings.Value.Audience,
                claims,
                expires: expiration,
                signingCredentials: credentials
            );

        private List<Claim> CreateClaims(TUser user, List<Claim>? customClaims = null)
        {
            try
            {
                var claims =
                    new List<Claim>
                    {
                        new (JwtRegisteredClaimNames.Sub, user.Id),
                        new (JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString()),
                        new (JwtRegisteredClaimNames.Iat, DateTimeOffset.UtcNow.ToUnixTimeSeconds().ToString()),
                        new (ClaimTypes.NameIdentifier, user.Id),
                        new (ClaimTypes.Name, user.UserName!),
                        new (ClaimTypes.Email, user.Email!),
                    };

                if (customClaims != null
                    && customClaims.Count > 0)
                {
                    claims.AddRange(customClaims);
                }

                return claims;
            }
            catch (Exception e)
            {
                _logger.LogError(exception: e, message: null);
                Console.WriteLine(e);
                throw;
            }
        }

        private SigningCredentials CreateSigningCredentials()
        {
            var symmetricSecurityKey = _jwtTokenSettings.Value.SymmetricSecurityKey;

            return new SigningCredentials(
                new SymmetricSecurityKey(
                    Encoding.UTF8.GetBytes(symmetricSecurityKey!)
                ),
                SecurityAlgorithms.HmacSha256
            );
        }
    }
}
