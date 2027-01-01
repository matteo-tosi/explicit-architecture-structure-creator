<Project Sdk="Microsoft.NET.Sdk">

  <!-- {{Comment_CoreTestProject}} -->

  <PropertyGroup>
    <IsPackable>false</IsPackable>
    <IsTestProject>true</IsTestProject>
  </PropertyGroup>

  <ItemGroup>
    <PackageReference Include="Microsoft.NET.Test.Sdk" Version="{{TestSdkVersion}}" />
    <PackageReference Include="MSTest.TestAdapter" Version="{{MsTestVersion}}" />
    <PackageReference Include="MSTest.TestFramework" Version="{{MsTestVersion}}" />
    <PackageReference Include="coverlet.collector" Version="{{CoverletVersion}}" />
  </ItemGroup>

  <ItemGroup>
    <ProjectReference Include="..\..\src\{{ProjectName}}.Core\{{ProjectName}}.Core.csproj" />
  </ItemGroup>

  <ItemGroup>
    <Using Include="Microsoft.VisualStudio.TestTools.UnitTesting" />
  </ItemGroup>

</Project>
