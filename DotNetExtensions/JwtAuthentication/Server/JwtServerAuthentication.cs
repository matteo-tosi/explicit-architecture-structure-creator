using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;
using System.Diagnostics.CodeAnalysis;
using System.Text;

namespace DotNetExtensions.JwtAuthentication.Server
{
    public static class JwtServerAuthentication
    {
        /// <summary>
        /// Permette di abilitare swagger per poter impostare il jwt token prima delle richieste
        /// </summary>
        public static IServiceCollection AddSwaggerJwtAuthentication(this IServiceCollection services, string apiTitle, string apiVersion)
        {
            _ = services.AddSwaggerGen(option =>
            {
                option.SwaggerDoc("v1", new OpenApiInfo { Title = apiTitle, Version = apiVersion });
                option.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
                {
                    In = ParameterLocation.Header,
                    Description = "Please enter a valid token",
                    Name = "Authorization",
                    Type = SecuritySchemeType.Http,
                    BearerFormat = "JWT",
                    Scheme = "Bearer"
                });
                option.AddSecurityRequirement(new OpenApiSecurityRequirement
                    {
                        {
                            new OpenApiSecurityScheme
                            {
                                Reference = new OpenApiReference
                                {
                                    Type=ReferenceType.SecurityScheme,
                                    Id="Bearer"
                                }
                            },
                            Array.Empty<string>()
                        }
                    });
                option.IgnoreObsoleteActions();
                option.IgnoreObsoleteProperties();
                option.CustomSchemaIds(type => type.FullName);
            });

            return services;
        }

        /// <summary>
        /// Permette di aggiungere l'autorizzazione tramite jwt al server
        /// </summary>
        /// <typeparam name="TUser">Tipo di utente Identity</typeparam>
        /// <typeparam name="TRole">Tipo di ruoli IdentityRole</typeparam>
        /// <typeparam name="TDbContext">Tipo di contesto del database</typeparam>
        public static IServiceCollection AddJwtServerAuthentication<TUser, [DynamicallyAccessedMembers(DynamicallyAccessedMemberTypes.PublicConstructors)] TRole, TDbContext>(this IServiceCollection services, ConfigurationManager configuration)
            where TUser : IdentityUser, new()
            where TRole : class
            where TDbContext : DbContext
        {
            var jwtSettingConfigurationSection = configuration.GetSection("JwtTokenSettings");

            // Aggiunge nella configurazione i setting così che siano reperibili da DI
            _ = services.Configure<JwtTokenSettings>(jwtSettingConfigurationSection);

            // Specify identity requirements
            // Must be added before .AddAuthentication otherwise a 404 is thrown on authorized endpoints
            _ = services
                 .AddIdentity<TUser, TRole>()
                 .AddRoles<TRole>()
                 .AddEntityFrameworkStores<TDbContext>()
                 .AddDefaultTokenProviders();

            _ = services.Configure<IdentityOptions>(options =>
            {
                // Default Lockout settings.
                options.Lockout.DefaultLockoutTimeSpan = TimeSpan.FromMinutes(5);
                options.Lockout.MaxFailedAccessAttempts = 5;
                options.Lockout.AllowedForNewUsers = true;

                // Default Password settings.
                options.Password.RequireDigit = true;
                options.Password.RequireLowercase = true;
                options.Password.RequireNonAlphanumeric = true;
                options.Password.RequireUppercase = true;
                options.Password.RequiredLength = 8;
                options.Password.RequiredUniqueChars = 1;

                // Default SignIn settings.
                options.SignIn.RequireConfirmedEmail = true;
                options.SignIn.RequireConfirmedPhoneNumber = false;
                options.User.RequireUniqueEmail = true;
            });

            _ = services.AddAuthentication(options =>
            {
                options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
                options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
                options.DefaultScheme = JwtBearerDefaults.AuthenticationScheme;
            }).AddJwtBearer(o
                => o.TokenValidationParameters =
                    new TokenValidationParameters
                    {
                        ValidIssuer = jwtSettingConfigurationSection["Issuer"],
                        ValidAudience = jwtSettingConfigurationSection["Audience"],
                        IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtSettingConfigurationSection["SymmetricSecurityKey"]!)),
                        ValidateIssuer = true,
                        ValidateAudience = true,
                        ValidateLifetime = true,
                        ValidateIssuerSigningKey = true
                    });

            _ = services.AddScoped<JwtIdentityService<TUser>, JwtIdentityService<TUser>>();

            return services;
        }
    }
}
