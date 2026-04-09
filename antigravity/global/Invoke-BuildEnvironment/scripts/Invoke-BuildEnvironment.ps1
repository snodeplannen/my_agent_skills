<#
.SYNOPSIS
    Universele C/C++ Build Environment Bootstrapper voor Windows.

.DESCRIPTION
    Dit script detecteert, configureert en initialiseert diverse C/C++ build environments direct in 
    je actieve PowerShell sessie. Het voorkomt het gedoe van het handmatig opzoeken van .bat bestanden 
    zoals 'vcvarsall.bat' of het lastig handmatig instellen van systeempaden.

    Het script voert de benodigde configuratie veilig uit op de achtergrond en laadt de resulterende 
    omgevingsvariabelen (zoals PATH, INCLUDE, LIB) rechtstreeks in het geheugen van de huidige 
    PowerShell sessie. Zodra je het PowerShell venster sluit, is alles weer schoon. Je Windows 
    registry blijft dus volledig onaangetast!

    Ondersteunde toolchains:
    - Microsoft Visual Studio (Enterprise, Community, Build Tools) incl. legacy versies.
    - MSYS2 (MinGW64, UCRT64, Clang64)
    - MinGW-w64 & legacy MinGW
    - LLVM / Clang
    - TDM-GCC-64
    - Strawberry Perl (ingebouwde GCC compiler)
    - Standalone Windows 10/11 SDK

.PARAMETER ListAvailable
    Ontdekkingsmodus (Switch). Zoekt de computer af naar alle bekende compilers, CMake en vcpkg 
    installaties en toont deze in een overzicht, zonder daadwerkelijk variabelen in te laden.

.PARAMETER Toolchain
    De gewenste compiler toolchain die je wilt inladen. 
    Beschikbare opties: 'MSVC', 'MSYS2', 'MinGW', 'LLVM', 'TDM-GCC', 'Strawberry', 'WinSDK'.
    (Standaard: 'MSVC' -> Microsoft Visual Studio)

.PARAMETER Architecture
    De doelarchitectuur voor de build. 
    Veelgebruikte opties zijn 'x64', 'x86', 'arm64', of 'arm'.
    (Standaard: 'x64')

.PARAMETER Version
    Hiermee kun je een specifieke versie van Visual Studio afdwingen als je er meerdere hebt geïnstalleerd.
    Bijvoorbeeld '2022' of '2019'.
    (Standaard: 'Latest' -> pakt automatisch de allernieuwste geïnstalleerde versie)

.PARAMETER EnableCMake
    (Switch). Zoekt naar CMake op je systeem en voegt dit toe aan je PATH als het nog niet beschikbaar is. 
    Bij MSVC valt deze parameter automatisch terug op de in Visual Studio ingebouwde CMake-versie als er 
    geen standalone versie is gevonden.

.PARAMETER EnableVcpkg
    (Switch). Zoekt naar de vcpkg package manager. Als deze is gevonden:
    1. Voegt het toe aan de PATH.
    2. Stelt de $env:VCPKG_ROOT variabele in.
    3. Stelt direct $env:CMAKE_TOOLCHAIN_FILE in zodat CMake je externe libraries automatisch kan vinden!

.PARAMETER OutputFormat
    Verandert de weergave bij het gebruik van de switch -ListAvailable. 
    Beschikbare opties: 'Table' (standaard), 'List', of 'Json'. 
    ('Json' is enorm handig voor CI/CD pipelines zoals GitHub Actions of GitLab CI).

.EXAMPLE
    .\Invoke-BuildEnvironment.ps1
    Start de standaard omgeving: Laadt de nieuwste versie van Visual Studio (MSVC) in voor 64-bit (x64) builds.

.EXAMPLE
    .\Invoke-BuildEnvironment.ps1 -ListAvailable
    Zoekt en toont alle geïnstalleerde toolchains op deze computer in een overzichtelijke tabel.

.EXAMPLE
    .\Invoke-BuildEnvironment.ps1 -Toolchain MSVC -Architecture x86 -EnableCMake -EnableVcpkg
    Laadt Visual Studio voor 32-bit (x86) builds, en configureert direct CMake en vcpkg voor C++ dependency management.

.EXAMPLE
    .\Invoke-BuildEnvironment.ps1 -Toolchain MSYS2 -EnableCMake
    Voegt de MSYS2 GCC/Clang compiler toe aan de sessie, configureert CMake, en stelt direct de C/C++ variabelen ($env:CC, $env:CXX) in.

.NOTES
    Auteur:  C/C++ Automation Tooling
    Versie:  2.5 (Enterprise Edition)
#>
[CmdletBinding(DefaultParameterSetName = 'Initialize')]
param(
    [Parameter(ParameterSetName = 'List', Mandatory = $true)]
    [switch]$ListAvailable,

    [Parameter(ParameterSetName = 'Initialize', Position = 0)]
    [ValidateSet("MSVC", "MSYS2", "MinGW", "LLVM", "TDM-GCC", "Strawberry", "WinSDK")]
    [string]$Toolchain = "MSVC",

    [Parameter(ParameterSetName = 'Initialize')]
    [ValidateSet("x64", "x86", "arm64", "arm")]
    [string]$Architecture = "x64",

    [Parameter(ParameterSetName = 'Initialize')]
    [string]$Version = "Latest",

    [Parameter(ParameterSetName = 'Initialize')]
    [switch]$EnableCMake,

    [Parameter(ParameterSetName = 'Initialize')]
    [switch]$EnableVcpkg,
    
    [Parameter(ParameterSetName = 'List')]
    [ValidateSet('Table', 'Json', 'List')]
    [string]$OutputFormat = 'Table'
)

$ErrorActionPreference = 'Stop'

# ====================================================================
# HELPER FUNCTIES
# ====================================================================

function Add-ToPath {
    param([string]$Dir)
    if (-not [string]::IsNullOrWhiteSpace($Dir) -and (Test-Path $Dir)) {
        $currentPaths = $env:PATH -split ';'
        if ($Dir -notin $currentPaths) {
            # Direct de variabele overschrijven om PowerShell cache direct wakker te schudden
            $env:PATH = "$Dir;$env:PATH"
            Write-Verbose "Toegevoegd aan PATH: $Dir"
        }
    }
}

function Import-BatchEnvironment {
    param([string]$BatPath, [string]$Arguments)
    
    Write-Verbose "Uitvoeren van batch script: $BatPath $Arguments"

    # Voorkom PATH-bloat bij herhaalde initialisatie in dezelfde sessie.
    # Sla de originele PATH op bij de eerste aanroep en herstel deze bij elke volgende.
    if (-not $env:_BUILDENV_ORIGINAL_PATH) {
        $env:_BUILDENV_ORIGINAL_PATH = $env:PATH
    } else {
        Write-Verbose "Herinitialisatie gedetecteerd: schone PATH baseline wordt hersteld."
        $env:PATH = $env:_BUILDENV_ORIGINAL_PATH
    }
    
    $tempFile = [IO.Path]::GetTempFileName()
    $tempBat  = [IO.Path]::ChangeExtension([IO.Path]::GetTempFileName(), ".bat")

    # Schrijf een wrapper .bat bestand dat vcvarsall aanroept en daarna alle
    # env vars naar een temp-bestand dumpt.
    $batLines = @(
        '@echo off'
        "call `"$BatPath`" $Arguments >NUL 2>&1"
        'if errorlevel 1 exit /b 1'
        "set > `"$tempFile`""
    )
    [System.IO.File]::WriteAllLines($tempBat, $batLines, [System.Text.Encoding]::ASCII)

    # Voer het BAT-bestand uit met een schone PATH zodat cmd.exe niet crasht
    # op "input line too long". We injecteren alleen de minimale systeempaden.
    $cleanPath = "$env:SystemRoot\system32;$env:SystemRoot;$env:SystemRoot\System32\Wbem"
    $savedPath = $env:PATH
    $env:PATH = $cleanPath
    
    try {
        cmd.exe /c "`"$tempBat`""
        $exitCode = $LASTEXITCODE
    } finally {
        # Herstel de PowerShell PATH ongeacht het resultaat
        $env:PATH = $savedPath
        Remove-Item $tempBat -Force -ErrorAction SilentlyContinue
    }
    
    if ($exitCode -ne 0 -or -not (Test-Path $tempFile) -or (Get-Item $tempFile).length -eq 0) {
        if (Test-Path $tempFile) { Remove-Item $tempFile -Force }
        throw "Kon omgevingsvariabelen niet laden. Controleer of de gewenste architectuur ('$Arguments') wel is geïnstalleerd."
    }

    $envData = Get-Content $tempFile
    Remove-Item $tempFile -Force

    $importedCount = 0
    foreach ($line in $envData) {
        if ($line -match "^([^=]+)=(.*)$") {
            $key = $matches[1]
            $val = $matches[2]
            
            # Bescherm systeemvariabelen (zodat je prompt er normaal uit blijft zien)
            if ($key -notmatch "^(PROMPT|PSModulePath|COMPUTERNAME|USERNAME|USERDOMAIN|OS|ComSpec)$") {
                Set-Item -Path "Env:\$key" -Value $val -ErrorAction SilentlyContinue
                $importedCount++
            }
        }
    }
    Write-Host "[+] Succesvol $importedCount variabelen geladen uit $(Split-Path $BatPath -Leaf)" -ForegroundColor Green
}

# ====================================================================
# DISCOVERY FUNCTIES
# ====================================================================

function Get-DiscoveredTools {
    $tools = @()

    $vswhere = Join-Path ${env:ProgramFiles(x86)} "Microsoft Visual Studio\Installer\vswhere.exe"
    if (Test-Path $vswhere) {
        $json = & $vswhere -all -prerelease -products * -format json | ConvertFrom-Json
        if ($json) {
            foreach ($vs in $json) {
                $bat = Join-Path $vs.installationPath "VC\Auxiliary\Build\vcvarsall.bat"
                if (-not (Test-Path $bat)) { $bat = Join-Path $vs.installationPath "VC\vcvarsall.bat" }
                
                $cmake = Join-Path $vs.installationPath "Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin"

                if (Test-Path $bat) {
                    $tools += [PSCustomObject]@{ 
                        Toolchain="MSVC"; Name=$vs.displayName; Version=$vs.installationVersion; 
                        Path=$bat; CMakePath=if(Test-Path $cmake){$cmake}else{$null}; IsBat=$true 
                    }
                }
            }
        }
    }

    $sdkReg = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows Kits\Installed Roots" -Name "KitsRoot10" -ErrorAction SilentlyContinue
    if ($sdkReg -and $sdkReg.KitsRoot10) {
        $sdkPath = Join-Path $sdkReg.KitsRoot10 "bin"
        if (Test-Path $sdkPath) {
            $versions = Get-ChildItem $sdkPath -Filter "10.0.*.0" -Directory | Sort-Object Name -Descending
            if ($versions) {
                $tools += [PSCustomObject]@{ 
                    Toolchain="WinSDK"; Name="Windows 10/11 SDK"; Version=$versions[0].Name; 
                    Path=Join-Path $versions[0].FullName $Architecture; IsBat=$false 
                }
            }
        }
    }

    $osTools = @(
        @{ Chain="MSYS2";       Name="MSYS2 UCRT64";     Bin="C:\msys64\ucrt64\bin"; Expected="gcc.exe" },
        @{ Chain="MSYS2";       Name="MSYS2 MinGW64";    Bin="C:\msys64\mingw64\bin"; Expected="gcc.exe" },
        @{ Chain="MSYS2";       Name="MSYS2 Clang64";    Bin="C:\msys64\clang64\bin"; Expected="clang.exe" },
        @{ Chain="MinGW";       Name="MinGW-w64";        Bin="C:\mingw64\bin"; Expected="gcc.exe" },
        @{ Chain="MinGW";       Name="MinGW (Legacy)";   Bin="C:\MinGW\bin"; Expected="gcc.exe" },
        @{ Chain="TDM-GCC";     Name="TDM-GCC-64";       Bin="C:\TDM-GCC-64\bin"; Expected="gcc.exe" },
        @{ Chain="LLVM";        Name="LLVM Clang";       Bin="${env:ProgramFiles}\LLVM\bin"; Expected="clang.exe" },
        @{ Chain="Strawberry";  Name="Strawberry Perl";  Bin="C:\Strawberry\c\bin"; Expected="gcc.exe" }
    )

    foreach ($t in $osTools) {
        if (Test-Path (Join-Path $t.Bin $t.Expected)) {
            $tools += [PSCustomObject]@{ Toolchain=$t.Chain; Name=$t.Name; Version="N/A"; Path=$t.Bin; IsBat=$false }
        }
    }

    return $tools | Sort-Object { if ($_.Version -ne "N/A") { [version]($_.Version -split '-')[0] } else { 0 } } -Descending
}

function Find-HelperTools {
    $helpers = @{}

    $cmdCmake = Get-Command cmake.exe -ErrorAction SilentlyContinue
    if ($cmdCmake) { 
        $helpers.CMake = $cmdCmake.Source | Split-Path -Parent 
    } else {
        $cmakePaths = @("${env:ProgramFiles}\CMake\bin", "${env:ProgramFiles(x86)}\CMake\bin")
        foreach ($p in $cmakePaths) { if (Test-Path (Join-Path $p "cmake.exe")) { $helpers.CMake = $p; break } }
    }

    $vcpkgPaths = @($env:VCPKG_ROOT, "C:\vcpkg", "C:\src\vcpkg", "D:\vcpkg", "$env:USERPROFILE\vcpkg", "$env:LOCALAPPDATA\vcpkg")
    foreach ($p in $vcpkgPaths) {
        if ($p -and (Test-Path (Join-Path $p "vcpkg.exe"))) { $helpers.Vcpkg = $p; break }
    }

    return $helpers
}

# ====================================================================
# MAIN EXECUTIE
# ====================================================================
try {
    $allTools = Get-DiscoveredTools
    $helpers = Find-HelperTools

    if ($ListAvailable) {
        if ($OutputFormat -eq 'Json') {
            # BUG FIX: Produceer daadwerkelijk JSON output wanneer -OutputFormat Json is opgegeven.
            $result = [ordered]@{
                Environments = @($allTools | ForEach-Object {
                    [ordered]@{
                        Toolchain = $_.Toolchain
                        Name      = $_.Name
                        Version   = $_.Version
                        Path      = $_.Path
                        CMakePath = if ($_ | Get-Member -Name CMakePath -ErrorAction SilentlyContinue) { $_.CMakePath } else { $null }
                        IsBat     = if ($_ | Get-Member -Name IsBat -ErrorAction SilentlyContinue) { $_.IsBat } else { $false }
                    }
                })
                Tools = [ordered]@{}
            }
            foreach ($entry in $helpers.GetEnumerator()) {
                $result.Tools[$entry.Key] = $entry.Value
            }
            $result | ConvertTo-Json -Depth 5
        } elseif ($OutputFormat -eq 'List') {
            Write-Host "`n=== Gevonden Build Omgevingen ===" -ForegroundColor Cyan
            if ($allTools) { $allTools | Format-List } else { Write-Host "Geen gevonden." }
            Write-Host "=== Gevonden Extra Tools ===" -ForegroundColor Cyan
            $helpers.GetEnumerator() | ForEach-Object { [PSCustomObject]@{ Tool = $_.Key; Path = $_.Value } } | Format-List
        } else {
            Write-Host "`n=== Gevonden Build Omgevingen ===" -ForegroundColor Cyan
            if ($allTools) { $allTools | Format-Table Toolchain, Name, Version, Path -AutoSize } else { Write-Host "Geen gevonden." }
            Write-Host "=== Gevonden Extra Tools ===" -ForegroundColor Cyan
            $helpers.GetEnumerator() | ForEach-Object { [PSCustomObject]@{ Tool = $_.Key; Path = $_.Value } } | Format-Table -AutoSize
        }
        return
    }

    $matches = $allTools | Where-Object { $_.Toolchain -eq $Toolchain }

    if ($Version -ne "Latest" -and $Toolchain -eq "MSVC") {
        $matches = $matches | Where-Object { $_.Name -match $Version -or $_.Version -match "^$Version" }
    }

    if ($Toolchain -eq "MSYS2") {
        $archFilter = if ($Architecture -eq "x86") { "MinGW32" } else { "UCRT64|MinGW64" }
        $matches = $matches | Where-Object { $_.Name -match $archFilter }
    }

    $selectedTool = $matches | Select-Object -First 1

    if (-not $selectedTool) {
        throw "Toolchain '$Toolchain' (versie: $Version / arch: $Architecture) is niet gevonden op dit systeem."
    }

    Write-Host "`n=> Initialiseren van Toolchain: $($selectedTool.Name)..." -ForegroundColor Yellow

    if ($selectedTool.IsBat) {
        Import-BatchEnvironment -BatPath $selectedTool.Path -Arguments $Architecture
        
        if ($EnableCMake -and (-not $helpers.CMake) -and $selectedTool.CMakePath) {
            $helpers.CMake = $selectedTool.CMakePath
        }
    } else {
        Add-ToPath $selectedTool.Path
        Write-Host "[+] $($selectedTool.Toolchain) toegevoegd aan PATH" -ForegroundColor Green
        
        if ($selectedTool.Toolchain -match "LLVM") {
            Set-Item -Path "Env:\CC" -Value "clang"
            Set-Item -Path "Env:\CXX" -Value "clang++"
        } elseif ($selectedTool.Toolchain -match "MSYS2|MinGW|TDM-GCC|Strawberry") {
            Set-Item -Path "Env:\CC" -Value "gcc"
            Set-Item -Path "Env:\CXX" -Value "g++"
        }
    }

    if ($EnableCMake) {
        if ($helpers.CMake) {
            Add-ToPath $helpers.CMake
            Write-Host "[+] CMake succesvol in PATH geconfigureerd." -ForegroundColor Green
        } else {
            Write-Warning "CMake is aangevraagd via -EnableCMake, maar kon niet worden gevonden."
        }
    }

    if ($EnableVcpkg) {
        if ($helpers.Vcpkg) {
            Set-Item -Path "Env:\VCPKG_ROOT" -Value $helpers.Vcpkg
            Add-ToPath $helpers.Vcpkg
            
            $tcFile = Join-Path $helpers.Vcpkg "scripts\buildsystems\vcpkg.cmake"
            if (Test-Path $tcFile) {
                Set-Item -Path "Env:\CMAKE_TOOLCHAIN_FILE" -Value $tcFile
            }
            Write-Host "[+] vcpkg geconfigureerd (VCPKG_ROOT = $($helpers.Vcpkg))" -ForegroundColor Green
        } else {
            Write-Warning "vcpkg is aangevraagd, maar kon niet worden gevonden."
        }
    }

    Write-Host "`nDe Build Omgeving is gereed voor gebruik!" -ForegroundColor Magenta

    # ====================================================================
    # VALIDATIE STAP
    # ====================================================================
    if ($Toolchain -eq "MSVC") {
        if (Get-Command "cl.exe" -ErrorAction SilentlyContinue) {
            Write-Host " -> [OK] Compiler 'cl.exe' is met succes gevonden!" -ForegroundColor Cyan
        } else {
            Write-Warning "Let op: cl.exe wordt nog steeds niet herkend. Staat de C++ workload geïnstalleerd in Visual Studio?"
        }
        if (Get-Command "msbuild.exe" -ErrorAction SilentlyContinue) {
            Write-Host " -> [OK] Buildtool 'msbuild.exe' is met succes gevonden!" -ForegroundColor Cyan
        }
    }

} catch {
    Write-Error "Er is een kritieke fout opgetreden: $_"
    exit 1
}