---
name: windows-build-environment
description: >-
  Use this skill when you need to compile C/C++ code, build a native project, run CMake, or use MSVC (Visual Studio), MinGW, MSYS2, or vcpkg on Windows. Trigger this if the user asks to "build the project", "use Visual Studio Enterprise", or if you encounter "command not found" errors for 'cl', 'msbuild', 'gcc', or 'cmake'. It runs a script to dynamically locate and inject the correct compiler paths into your PowerShell session.
---

# Windows C/C++ Build Environment Setup

## Context
Windows native C/C++ compilers (like Visual Studio MSVC) are not added to the system `$env:PATH` by default. You MUST run the bundled initialization script to inject the required environment variables (`PATH`, `INCLUDE`, `LIB`) into your session BEFORE executing any native build commands.

## Available Scripts
- `scripts/Invoke-BuildEnvironment.ps1` — Discovers and initializes the requested toolchain, CMake, and vcpkg.

## Workflow: Plan, Execute, Validate

### 1. Plan (Discovery & Parsing)
If you do not know which toolchains or specific Visual Studio editions are installed on the user's host, run the discovery mode. 
**Agent Instruction:** ALWAYS use `-OutputFormat Json`. Language models parse JSON much more reliably than terminal tables, preventing hallucinations about truncated paths.

**Command:**
```powershell
./scripts/Invoke-BuildEnvironment.ps1 -ListAvailable -OutputFormat Json
```

**Expected JSON Output Format:**
The script returns a JSON object containing `Environments` (compilers) and `Tools` (CMake/vcpkg). Example of a machine with multiple MSVC installations:
```json
{
  "Environments": [
    {
      "Toolchain": "MSVC",
      "Name": "Visual Studio Enterprise 2022",
      "Version": "17.14.37027.9",
      "Path": "C:\\Program Files\\Microsoft Visual Studio\\2022\\Enterprise\\VC\\Auxiliary\\Build\\vcvarsall.bat",
      "CMakePath": "C:\\Program Files\\Microsoft Visual Studio\\2022\\Enterprise\\Common7\\IDE\\CommonExtensions\\Microsoft\\CMake\\CMake\\bin",
      "IsBat": true
    },
    {
      "Toolchain": "MSVC",
      "Name": "Visual Studio Build Tools 2022",
      "Version": "17.14.37027.9",
      "Path": "C:\\Program Files (x86)\\Microsoft Visual Studio\\2022\\BuildTools\\VC\\Auxiliary\\Build\\vcvarsall.bat",
      "CMakePath": null,
      "IsBat": true
    }
  ],
  "Tools": {
    "CMake": "C:\\Program Files\\CMake\\bin",
    "Vcpkg": "C:\\vcpkg"
  }
}

**Parsing Strategy:** To target a specific installation, extract a unique substring from the `Name` or `Version` field in the JSON array (e.g., `"Enterprise 2022"` or `"Build Tools"`). Pass this exact substring to the `-Version` parameter during the Execute phase.

### 2. Execute (Initialization)
**⚠️ CRITICAL GOTCHA:** AI agents often run terminal commands in stateless subprocesses. If you run the setup script and then run the build command in a *separate* execution block, the environment variables will be lost. You **MUST** chain the commands or use dot-sourcing (`. `) to ensure the environment persists for the build commands in the same execution context.

**Pattern 1: Visual Studio 2022 Enterprise with MSBuild (User's Preferred Default)**
If the user prefers Enterprise, or if the project contains a `.sln` or `.vcxproj` file, use the `-Version` parameter to filter for Enterprise and use `msbuild`.
```powershell
. ./scripts/Invoke-BuildEnvironment.ps1 -Toolchain MSVC -Version "Enterprise 2022" -Architecture x64
msbuild "MySolution.sln" /p:Configuration=Release /p:Platform=x64
```

**Pattern 2: Visual Studio 2022 Enterprise with CMake & vcpkg**
If the project uses `CMakeLists.txt`. *(Note: Passing `-EnableVcpkg` automatically configures `$env:CMAKE_TOOLCHAIN_FILE` for you!)*
```powershell
. ./scripts/Invoke-BuildEnvironment.ps1 -Toolchain MSVC -Version "Enterprise 2022" -EnableCMake -EnableVcpkg
cmake -B build -S .
cmake --build build --config Release
```

**Pattern 3: Open-source toolchains (GCC / MSYS2 / MinGW)**
```powershell
. ./scripts/Invoke-BuildEnvironment.ps1 -Toolchain MSYS2 -Architecture x64
gcc main.cpp -o app.exe
```

### 3. Validate
Before assuming the build will work, quickly validate if the intended compiler was successfully loaded into your current session:
```powershell
Get-Command cl.exe      # For MSVC (Visual Studio)
Get-Command msbuild.exe # For MSVC (Visual Studio MSBuild)
Get-Command gcc.exe     # For MSYS2/MinGW Open Source Compilers
```

## Parameter Reference
- `-ListAvailable`: Switch to enter Discovery Mode. Does not load environment variables.
- `-OutputFormat`: Used with `-ListAvailable`. Options: `Table`, `List`, `Json`. Always use `Json` for agentic parsing.
- `-Toolchain <String>`: `MSVC` (default), `MSYS2`, `MinGW`, `LLVM`, `TDM-GCC`, `Strawberry`, `WinSDK`.
- `-Architecture <String>`: `x64` (default), `x86`, `arm64`, `arm`.
- `-Version <String>`: Substring matched against the JSON `Name` or `Version` properties to target a specific edition (e.g., `Enterprise 2022`, `Build Tools`). Default: `Latest`.
- `-EnableCMake`: Switch to add `cmake.exe` to PATH. Falls back to MSVC's bundled CMake if no standalone is found.
- `-EnableVcpkg`: Switch to add `vcpkg` to PATH and securely auto-configure `CMAKE_TOOLCHAIN_FILE`.
```
