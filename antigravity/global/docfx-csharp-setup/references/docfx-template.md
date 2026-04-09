---
description: >-
  Full docfx.json configuration template for C# projects with metadata extraction,
  content mapping, and site building options.
metadata:
  tags: [docfx, configuration, template, json]
---

# DocFX Configuration Template

Copy and adapt this `docfx.json` for your project. Place it in `docs/docfx.json`.

## Template

```json
{
  "$schema": "https://raw.githubusercontent.com/dotnet/docfx/main/schemas/docfx.schema.json",
  "metadata": [
    {
      "src": [
        {
          "src": "..",
          "files": [
            "**/*.csproj"
          ]
        }
      ],
      "dest": "api",
      "properties": {
        "Configuration": "Release",
        "Docfx": "true"
      }
    }
  ],
  "build": {
    "content": [
      {
        "files": [
          "api/**.yml",
          "api/index.md",
          "toc.yml",
          "*.md"
        ],
        "exclude": [
          "_site/**"
        ]
      },
      {
        "src": "..",
        "files": [
          "*.md"
        ],
        "exclude": [
          "_site/**"
        ]
      }
    ],
    "resource": [
      {
        "files": [
          "images/**"
        ]
      }
    ],
    "output": "_site",
    "template": [
      "default",
      "modern"
    ],
    "globalMetadata": {
      "_appName": "",
      "_appTitle": "",
      "_enableSearch": true,
      "pdf": true
    }
  }
}
```

## Configuration Explained

### `metadata` Section

| Field | Purpose |
|-------|---------|
| `src.src: ".."` | Points to the project root (one level up from `docs/`) |
| `src.files: ["**/*.csproj"]` | Discovers all `.csproj` files for API extraction |
| `dest: "api"` | Output directory for generated API YAML files |
| `properties.Configuration` | MSBuild configuration to use during metadata extraction |
| `properties.Docfx: "true"` | Custom property for conditional compilation (e.g., excluding XAML) |

### `build.content` Section

The first content block picks up generated API files and local markdown in the `docs/` dir.

The second content block (with `src: ".."`) includes markdown files from the project root — CHANGELOG.md, README.md, ARCHITECTURE.md, etc. This is critical for including project-level documentation in the site without duplicating files.

### `build.template`

- `default` — Base HTML template
- `modern` — Bootstrap 5 responsive template with dark mode, search, and PDF export

### `globalMetadata`

| Field | Purpose |
|-------|---------|
| `_appName` | Application name shown in the header. Leave empty for no brand. |
| `_appTitle` | Browser tab title suffix |
| `_enableSearch` | Enables the full-text search index (`index.json`) |
| `pdf` | Generates downloadable PDF files per TOC section |

## Customization

### Multiple Projects in One Solution

```json
"src": [
  {
    "src": "..",
    "files": [
      "ProjectA/*.csproj",
      "ProjectB/*.csproj"
    ],
    "exclude": [
      "Tests/**"
    ]
  }
]
```

### Excluding Test Projects

```json
"src": [
  {
    "src": "..",
    "files": ["**/*.csproj"],
    "exclude": ["**/*.Tests.csproj", "**/tests/**"]
  }
]
```

### Conditional XAML Exclusion for WPF

When DocFX runs MSBuild to extract metadata, WPF XAML files can cause errors.
Use the `Docfx` property to conditionally exclude them:

```xml
<!-- In .csproj -->
<ItemGroup Condition="'$(Docfx)' != 'true'">
  <Page Include="Controls\mycontrol.xaml">
    <Generator>MSBuild:Compile</Generator>
    <SubType>Designer</SubType>
  </Page>
</ItemGroup>
```

This skips XAML compilation during DocFX metadata extraction while preserving it for normal builds.
