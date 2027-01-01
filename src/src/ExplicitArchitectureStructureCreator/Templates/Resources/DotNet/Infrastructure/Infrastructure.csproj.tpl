<Project Sdk="Microsoft.NET.Sdk">

  <!-- {{Comment_InfrastructureProject}} -->

  <ItemGroup>
    <PackageReference Include="Microsoft.Extensions.Logging.Abstractions" Version="{{LoggingAbstractionsVersion}}" />
  </ItemGroup>

  <ItemGroup>
    <ProjectReference Include="..\{{ProjectName}}.Core\{{ProjectName}}.Core.csproj" />
  </ItemGroup>

</Project>
