---
description: >-
  WPF-specific MSBuild target configuration for DocFX compatibility.
  Covers Microsoft.WPF.targets import, XAML conditional exclusion, and
  .NET Framework 4.x build requirements.
metadata:
  tags: [wpf, msbuild, targets, xaml, net-framework]
---

# WPF Project Configuration for DocFX

WPF projects using .NET Framework have specific MSBuild requirements that must be addressed before DocFX can extract metadata and the project can compile correctly.

## Problem: Missing `InitializeComponent`

When a WPF `.csproj` only imports `Microsoft.CSharp.targets`, the XAML compiler (`PresentationBuildTasks`) never runs. This means:

- No `.g.cs` partial classes are generated
- `InitializeComponent()` does not exist
- Named XAML elements (e.g., `x:Name="ControlPanel"`) are not generated as fields
- Result: 40+ compile errors like `'MyControl' does not contain a definition for 'InitializeComponent'`

## Solution: Import WPF Targets

Add **both** target imports at the bottom of your `.csproj`:

```xml
<!-- MSBuild C# targets: Csc task and standard build logic -->
<Import Project="$(MSBuildToolsPath)\Microsoft.CSharp.targets" />

<!-- WPF targets: PresentationBuildTasks for XAML-to-BAML compilation and .g.cs generation -->
<Import Project="$(MSBuildExtensionsPath)\Microsoft\WPF\v4.0\Microsoft.WPF.targets"
        Condition="Exists('$(MSBuildExtensionsPath)\Microsoft\WPF\v4.0\Microsoft.WPF.targets')" />
```

> **CRITICAL:** `Microsoft.CSharp.targets` must come FIRST. The WPF targets extend the C# build pipeline.

## WPF ProjectTypeGuids

For Visual Studio 2022 to correctly recognize a WPF project and load the XAML designer, add the WPF GUID:

```xml
<PropertyGroup>
  <OutputType>Library</OutputType>
  <ProjectTypeGuids>{60dc8134-eba5-43b8-bcc9-bb4bc16c2548};{FAE04EC0-301F-11D3-BF4B-00C04F79EFBC}</ProjectTypeGuids>
  <!-- ... -->
</PropertyGroup>
```

| GUID | Meaning |
|------|---------|
| `{60dc8134-...}` | WPF project type |
| `{FAE04EC0-...}` | C# project type |

## Conditional XAML Exclusion for DocFX

DocFX metadata extraction runs MSBuild internally. XAML compilation during this phase often fails because the DocFX MSBuild environment lacks WPF tooling. Wrap XAML page items in a condition:

```xml
<ItemGroup Condition="'$(Docfx)' != 'true'">
  <Page Include="Controls\checkbox.xaml">
    <Generator>MSBuild:Compile</Generator>
    <SubType>Designer</SubType>
  </Page>
  <!-- ... more XAML files ... -->
</ItemGroup>
```

Then in `docfx.json`, set the property:

```json
"properties": {
  "Docfx": "true"
}
```

This skips XAML compilation during document generation while preserving it for normal builds.

## Resource Serialization Setting

For .NET Framework projects with embedded `.resx` resources:

```xml
<PropertyGroup>
  <!-- Set to false to avoid MSB3822/MSB3823 errors about System.Resources.Extensions -->
  <GenerateResourceUsePreserializedResources>false</GenerateResourceUsePreserializedResources>
</PropertyGroup>
```

Setting this to `true` requires the `System.Resources.Extensions` NuGet package to be properly restored. When in doubt, keep it `false`.

## Building WPF Projects

**IMPORTANT:** `dotnet build` uses the .NET SDK MSBuild which does NOT support .NET Framework 4.x WPF projects.

You MUST use Visual Studio's MSBuild:

```bash
# Find your MSBuild path (varies by VS edition):
& "C:\Program Files\Microsoft Visual Studio\2022\Enterprise\MSBuild\Current\Bin\MSBuild.exe" ^
    YourProject.csproj /p:Configuration=Release /restore /v:minimal

# Common paths:
# Enterprise: C:\Program Files\Microsoft Visual Studio\2022\Enterprise\MSBuild\Current\Bin\MSBuild.exe
# Professional: C:\Program Files\Microsoft Visual Studio\2022\Professional\MSBuild\Current\Bin\MSBuild.exe
# Community: C:\Program Files\Microsoft Visual Studio\2022\Community\MSBuild\Current\Bin\MSBuild.exe
```

## Solution File Format

Ensure your `.sln` uses VS 2022 format to avoid upgrade dialogs:

```
Microsoft Visual Studio Solution File, Format Version 12.00
# Visual Studio Version 17
VisualStudioVersion = 17.0.31903.59
MinimumVisualStudioVersion = 10.0.40219.1
```

Using `Format Version 11.00` (VS 2010) triggers a "One-way upgrade" dialog every time VS 2022 opens the solution.
