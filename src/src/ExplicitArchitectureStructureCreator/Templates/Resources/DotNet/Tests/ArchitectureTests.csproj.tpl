<Project Sdk="Microsoft.NET.Sdk">

  <!-- {{Comment_ArchitectureTestProject}} -->

  <PropertyGroup>
    <IsPackable>false</IsPackable>
    <IsTestProject>true</IsTestProject>
  </PropertyGroup>

  <ItemGroup>
    <PackageReference Include="Microsoft.NET.Test.Sdk" Version="{{TestSdkVersion}}" />
    <PackageReference Include="MSTest.TestAdapter" Version="{{MsTestVersion}}" />
    <PackageReference Include="MSTest.TestFramework" Version="{{MsTestVersion}}" />
    <PackageReference Include="NetArchTest.Rules" Version="{{NetArchTestVersion}}" />
  </ItemGroup>

  <ItemGroup>
    <ProjectReference Include="..\..\src\{{ProjectName}}.Core\{{ProjectName}}.Core.csproj" />
    <ProjectReference Include="..\..\src\{{ProjectName}}.Infrastructure\{{ProjectName}}.Infrastructure.csproj" />
  </ItemGroup>

  <ItemGroup>
    <Using Include="Microsoft.VisualStudio.TestTools.UnitTesting" />
  </ItemGroup>

</Project>
