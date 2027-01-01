<Project Sdk="Microsoft.NET.Sdk">

  <!--
    {{Comment_CoreProject}}
  -->

  <ItemGroup>
    <ProjectReference Include="..\..\lib\DotNetExtensions\DotNetExtensions.csproj" />
  </ItemGroup>

  <ItemGroup>
    <InternalsVisibleTo Include="{{ProjectName}}.Core.Tests" />
  </ItemGroup>

</Project>
