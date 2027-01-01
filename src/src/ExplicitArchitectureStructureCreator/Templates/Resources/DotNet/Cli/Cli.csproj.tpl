<Project Sdk="Microsoft.NET.Sdk">

  <!-- {{Comment_CliProject}} -->

  <PropertyGroup>
    <OutputType>Exe</OutputType>
  </PropertyGroup>

  <ItemGroup>
    <PackageReference Include="Microsoft.Extensions.DependencyInjection" Version="{{DiVersion}}" />
    <PackageReference Include="Microsoft.Extensions.Logging.Console" Version="{{LoggingConsoleVersion}}" />
  </ItemGroup>

  <ItemGroup>
    <ProjectReference Include="..\..\{{ProjectName}}.Core\{{ProjectName}}.Core.csproj" />
    <ProjectReference Include="..\..\{{ProjectName}}.Infrastructure\{{ProjectName}}.Infrastructure.csproj" />
  </ItemGroup>

</Project>
