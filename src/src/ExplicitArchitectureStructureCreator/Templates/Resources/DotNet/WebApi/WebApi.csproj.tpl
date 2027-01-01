<Project Sdk="Microsoft.NET.Sdk.Web">

  <!-- {{Comment_WebApiProject}} -->

  <ItemGroup>
    <PackageReference Include="Swashbuckle.AspNetCore" Version="{{SwashbuckleVersion}}" />
  </ItemGroup>

  <ItemGroup>
    <ProjectReference Include="..\..\{{ProjectName}}.Core\{{ProjectName}}.Core.csproj" />
    <ProjectReference Include="..\..\{{ProjectName}}.Infrastructure\{{ProjectName}}.Infrastructure.csproj" />
  </ItemGroup>

</Project>
