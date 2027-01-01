using DotNetExtensions.DomainAbstraction.Exception;
using DotNetExtensions.Mediator.DiRegisterHelper;
using {{ProjectName}}.Core;
using {{ProjectName}}.Infrastructure;

// {{Comment_CompositionRoot}}
var {{Code_builder}} = WebApplication.CreateBuilder(args);
{{Code_builder}}.Services.AddControllers();
{{Code_builder}}.Services.AddEndpointsApiExplorer();
{{Code_builder}}.Services.AddSwaggerGen();
{{Code_builder}}.Services.AddCqrsMediator(CoreAssembly.Assembly); // {{Comment_RegisterHandlers}}
{{Code_builder}}.Services.AddInfrastructure(); // {{Comment_RegisterAdapters}}
var {{Code_application}} = {{Code_builder}}.Build();

// {{Comment_BusinessErrors}}
{{Code_application}}.Use(async ({{Code_context}}, {{Code_next}}) =>
{
    try
    {
        await {{Code_next}}({{Code_context}});
    }
    catch (DomainException {{Code_exception}})
    {
        {{Code_context}}.Response.StatusCode = StatusCodes.Status400BadRequest;
        await {{Code_context}}.Response.WriteAsJsonAsync(new { {{Code_error}} = {{Code_exception}}.Message });
    }
    catch (AggregateNotFoundException {{Code_exception}})
    {
        {{Code_context}}.Response.StatusCode = StatusCodes.Status404NotFound;
        await {{Code_context}}.Response.WriteAsJsonAsync(new { {{Code_error}} = {{Code_exception}}.Message });
    }
});
if ({{Code_application}}.Environment.IsDevelopment())
{
    {{Code_application}}.UseSwagger();
    {{Code_application}}.UseSwaggerUI();
}
{{Code_application}}.MapControllers();
{{Code_application}}.Run();
