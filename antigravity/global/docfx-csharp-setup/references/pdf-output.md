---
description: >-
  How DocFX generates PDFs, where they end up, and how to copy/rename
  them to human-readable filenames for different project structures.
metadata:
  tags: [docfx, pdf, output, msbuild, naming]
---

# PDF Output Configuration

DocFX can generate PDF files alongside the HTML site. This guide explains how PDFs are named, where they are placed, and how to configure your MSBuild target to copy them with meaningful filenames.

## How DocFX Names PDFs

DocFX **always** names PDFs `toc.pdf`. The filename is derived from the `toc.yml` file that defines the section, and this is **not configurable** in DocFX itself.

A typical `_site/` structure after a build:

```
docs/_site/
├── toc.pdf              ← PDF of all conceptual docs (README, Architecture, etc.)
├── api/
│   └── toc.pdf          ← PDF of the full API Reference
├── guides/
│   └── toc.pdf          ← PDF of a "guides" sub-section (if you have one)
└── index.html
```

**Rule:** Every directory that has its own `toc.yml` entry with `href: subdirectory/` will produce a separate `toc.pdf` in that subdirectory of `_site/`.

## Mapping TOC Structure to PDFs

The number and location of PDFs depends entirely on your `toc.yml` structure:

| `toc.yml` entry | Generated PDF path |
|---|---|
| `- name: API` `href: api/` | `_site/api/toc.pdf` |
| `- name: Guides` `href: guides/` | `_site/guides/toc.pdf` |
| `- name: Tutorials` `href: tutorials/` | `_site/tutorials/toc.pdf` |
| Root `toc.yml` itself | `_site/toc.pdf` |

## Enabling PDF Generation

In `docfx.json`, set `pdf: true` in `globalMetadata`:

```json
"globalMetadata": {
  "_enableSearch": true,
  "pdf": true
}
```

## MSBuild Copy Target Pattern

Since DocFX always uses `toc.pdf`, use MSBuild `Copy` tasks to rename them. **Adapt this pattern to your project's TOC structure:**

```xml
<Target Name="GenerateDocFX" AfterTargets="Build">
  <Message Text="Running DocFX..." Importance="high" />
  <Exec Command="dotnet docfx docs\docfx.json" />

  <!-- ADAPT THESE: one Copy per toc.pdf your project generates -->

  <!-- Root docs PDF (conceptual documentation) -->
  <Copy SourceFiles="docs\_site\toc.pdf"
        DestinationFiles="$(MSBuildProjectDirectory)\$(AssemblyName) - Full Documentation.pdf"
        Condition="Exists('docs\_site\toc.pdf')" />

  <!-- API Reference PDF -->
  <Copy SourceFiles="docs\_site\api\toc.pdf"
        DestinationFiles="$(MSBuildProjectDirectory)\$(AssemblyName) - API Reference.pdf"
        Condition="Exists('docs\_site\api\toc.pdf')" />

  <!-- Example: Guides sub-section (add if your toc.yml has a guides/ entry) -->
  <!--
  <Copy SourceFiles="docs\_site\guides\toc.pdf"
        DestinationFiles="$(MSBuildProjectDirectory)\$(AssemblyName) - Developer Guide.pdf"
        Condition="Exists('docs\_site\guides\toc.pdf')" />
  -->

  <Message Text="PDF documentation copied to project root." Importance="high" />
</Target>
```

## How to Determine Your PDF Paths

1. Build your project once with `"pdf": true` in `docfx.json`
2. Search for all generated PDFs:
   ```bash
   # PowerShell
   Get-ChildItem -Path docs\_site -Filter "toc.pdf" -Recurse | Select-Object FullName, Length
   ```
3. For each found `toc.pdf`, add a `<Copy>` task with a descriptive destination filename

## Naming Conventions

Use `$(AssemblyName)` from MSBuild to make names project-agnostic:

| Source | Suggested Destination |
|---|---|
| `_site\toc.pdf` | `$(AssemblyName) - Documentation.pdf` |
| `_site\api\toc.pdf` | `$(AssemblyName) - API Reference.pdf` |
| `_site\guides\toc.pdf` | `$(AssemblyName) - Developer Guide.pdf` |
| `_site\tutorials\toc.pdf` | `$(AssemblyName) - Tutorials.pdf` |

## .gitignore

Generated PDFs are build artifacts. Exclude them:

```gitignore
docs/*.pdf
docs/*.docx
```

## DocFX Output Formats Summary

| Format | DocFX support | Notes |
|--------|---------------|-------|
| **HTML** | ✅ Native | Primary output in `_site/` |
| **PDF** | ✅ Native | Requires `"pdf": true` in `globalMetadata` |
| **Markdown** | ⚠️ Input only | API metadata extracted as YAML, not markdown |
| **DOCX** | ❌ Not supported | Use external tooling (e.g., `xmldoc2docx`) |
