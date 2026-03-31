#Requires -Version 7.0

# Builds compile-only shim assemblies for hosted validation and Coverity capture.
# This is a CI-focused path; developers with a real UE installation should use the normal UE references.

[CmdletBinding()]
param(
    [string[]]$Directory = @('Examples'),
    [string]$Configuration = 'Release',
    [string]$ShimProjectsPath,
    [string]$ShimManifestPath,
    [string]$GeneratedShimProjectsPath,
    [string]$ShimOutputPath,
    [switch]$Rebuild
)

$ErrorActionPreference = 'Stop'

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path

if (-not $ShimProjectsPath) {
    $ShimProjectsPath = Join-Path $repoRoot 'shims'
}

if (-not $ShimManifestPath) {
    $ShimManifestPath = Join-Path $ShimProjectsPath 'shim-projects.psd1'
}

if (-not $GeneratedShimProjectsPath) {
    $GeneratedShimProjectsPath = Join-Path $repoRoot '.tmp\generated-shims'
}

if (-not $ShimOutputPath) {
    $ShimOutputPath = Join-Path $ShimProjectsPath "artifacts\$Configuration"
}

$resolvedShimProjectsPath = (Resolve-Path $ShimProjectsPath).Path
$resolvedShimManifestPath = (Resolve-Path $ShimManifestPath).Path
$resolvedGeneratedShimProjectsPath = [System.IO.Path]::GetFullPath($GeneratedShimProjectsPath)
$shimDirectoryBuildPropsPath = Join-Path $resolvedShimProjectsPath 'Directory.Build.props'
$buildScriptPath = Join-Path $PSScriptRoot 'Build-AddIns.ps1'

function Ensure-NetFrameworkReferenceAssemblies {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$WorkspaceRoot
    )

    $packageId = 'Microsoft.NETFramework.ReferenceAssemblies.net481'
    $packageVersion = '1.0.3'
    $packageRoot = Join-Path $WorkspaceRoot '.tmp\netfx-reference-assemblies'
    $packageDir = Join-Path $packageRoot "$packageId.$packageVersion"
    $packageArchive = Join-Path $packageRoot "$packageId.$packageVersion.nupkg"
    $referenceDir = Join-Path $packageDir 'build\.NETFramework\v4.8.1'
    $frameworkRoot = Join-Path $packageDir 'build\'

    if (-not (Test-Path -LiteralPath $referenceDir)) {
        $null = New-Item -ItemType Directory -Path $packageRoot -Force

        $packageUrl = "https://www.nuget.org/api/v2/package/$packageId/$packageVersion"
        Write-Host ("Downloading .NET Framework reference assemblies from {0}" -f $packageUrl) -ForegroundColor Cyan
        Invoke-WebRequest -Uri $packageUrl -OutFile $packageArchive

        if (Test-Path -LiteralPath $packageDir) {
            Remove-Item -LiteralPath $packageDir -Recurse -Force
        }

        Expand-Archive -Path $packageArchive -DestinationPath $packageDir -Force
    }

    if (-not (Test-Path -LiteralPath $referenceDir)) {
        throw "Reference assembly directory not found after package extraction: $referenceDir"
    }

    return [PSCustomObject]@{
        FrameworkPathOverride = $referenceDir
        TargetFrameworkRootPath = $frameworkRoot
    }
}

$shimManifest = Import-PowerShellDataFile -Path $resolvedShimManifestPath
$shimProjects = if ($shimManifest.ContainsKey('Projects')) {
    $shimManifest.Projects
}
else {
    $null
}

if (-not $shimProjects -or $shimProjects.Count -eq 0) {
    throw "No shim projects were defined in $resolvedShimManifestPath"
}

if (Test-Path -LiteralPath $resolvedGeneratedShimProjectsPath) {
    Remove-Item -LiteralPath $resolvedGeneratedShimProjectsPath -Recurse -Force
}

$null = New-Item -ItemType Directory -Path $resolvedGeneratedShimProjectsPath -Force

foreach ($projectEntry in $shimProjects.GetEnumerator()) {
    $projectName = [string]$projectEntry.Key
    $projectConfig = $projectEntry.Value
    $rootNamespace = if ($projectConfig.RootNamespace) {
        [string]$projectConfig.RootNamespace
    }
    else {
        $projectName
    }

    $projectLines = [System.Collections.Generic.List[string]]::new()
    $projectLines.Add('<Project Sdk="Microsoft.NET.Sdk">')
    $projectLines.Add(('  <Import Project="{0}" />' -f $shimDirectoryBuildPropsPath.Replace('&', '&amp;')))
    $projectLines.Add('  <PropertyGroup>')
    $projectLines.Add("    <AssemblyName>$projectName</AssemblyName>")
    $projectLines.Add("    <RootNamespace>$rootNamespace</RootNamespace>")
    $projectLines.Add('  </PropertyGroup>')

    if ($projectConfig.ContainsKey('CompileInclude')) {
        $compileIncludePath = [string]$projectConfig.CompileInclude
        if (-not [System.IO.Path]::IsPathRooted($compileIncludePath)) {
            $compileIncludePath = [System.IO.Path]::GetFullPath((Join-Path $resolvedShimProjectsPath $compileIncludePath))
        }

        $projectLines.Add('  <ItemGroup>')
        $projectLines.Add(('    <Compile Include="{0}" />' -f $compileIncludePath.Replace('&', '&amp;')))
        $projectLines.Add('  </ItemGroup>')
    }

    $projectLines.Add('</Project>')

    $generatedProjectPath = Join-Path $resolvedGeneratedShimProjectsPath "$projectName.csproj"
    $projectLines -join [Environment]::NewLine | Set-Content -LiteralPath $generatedProjectPath -Encoding utf8
}

$projects = Get-ChildItem -Path $resolvedGeneratedShimProjectsPath -Filter '*.csproj' -File | Sort-Object Name
if (-not $projects) {
    throw "No generated shim projects found under $resolvedGeneratedShimProjectsPath"
}

foreach ($project in $projects) {
    Write-Host ("Building shim assembly: {0}" -f $project.Name) -ForegroundColor Cyan
    $shimBuildArgs = @(
        'build'
        $project.FullName
        '-c'
        $Configuration
        '-nologo'
    )

    if ($Rebuild) {
        $shimBuildArgs += '-t:Rebuild'
    }

    dotnet @shimBuildArgs
    if ($LASTEXITCODE -ne 0) {
        throw ("Shim build failed: {0}" -f $project.FullName)
    }
}

$resolvedShimOutputPath = (Resolve-Path $ShimOutputPath).Path
$previousReferencePath = $env:UNIFIED_ENGINEERING_REFERENCE_PATH
$previousFrameworkPathOverride = $env:FrameworkPathOverride
$previousTargetFrameworkRootPath = $env:TargetFrameworkRootPath
$targetDirectories = foreach ($entry in $Directory) {
    foreach ($candidate in ($entry -split ',')) {
        $trimmed = $candidate.Trim().Trim([char[]]@("'", '"'))
        if (-not [string]::IsNullOrWhiteSpace($trimmed)) {
            $trimmed
        }
    }
}

try {
    $env:UNIFIED_ENGINEERING_REFERENCE_PATH = $resolvedShimOutputPath

    if (-not $IsWindows) {
        $netFrameworkReferences = Ensure-NetFrameworkReferenceAssemblies -WorkspaceRoot $repoRoot
        $env:FrameworkPathOverride = $netFrameworkReferences.FrameworkPathOverride
        $env:TargetFrameworkRootPath = $netFrameworkReferences.TargetFrameworkRootPath

        Write-Host ("Using .NET Framework reference assemblies from: {0}" -f $env:FrameworkPathOverride) -ForegroundColor Yellow
    }

    if ($env:TF_BUILD) {
        Write-Host ("##vso[task.setvariable variable=UNIFIED_ENGINEERING_REFERENCE_PATH]{0}" -f $resolvedShimOutputPath)
    }

    Write-Host ("Using fake UE references from: {0}" -f $resolvedShimOutputPath) -ForegroundColor Yellow

    foreach ($targetDirectory in $targetDirectories) {
        Write-Host ("Compiling with fake UE references: {0}" -f $targetDirectory) -ForegroundColor Yellow
        & $buildScriptPath -Directory $targetDirectory -Configuration $Configuration -SkipPostBuildEvent -Rebuild:$Rebuild
        if ($LASTEXITCODE -ne 0) {
            exit $LASTEXITCODE
        }
    }

    exit 0
}
finally {
    if ([string]::IsNullOrWhiteSpace($previousReferencePath)) {
        Remove-Item Env:UNIFIED_ENGINEERING_REFERENCE_PATH -ErrorAction SilentlyContinue
    }
    else {
        $env:UNIFIED_ENGINEERING_REFERENCE_PATH = $previousReferencePath
    }

    if ([string]::IsNullOrWhiteSpace($previousFrameworkPathOverride)) {
        Remove-Item Env:FrameworkPathOverride -ErrorAction SilentlyContinue
    }
    else {
        $env:FrameworkPathOverride = $previousFrameworkPathOverride
    }

    if ([string]::IsNullOrWhiteSpace($previousTargetFrameworkRootPath)) {
        Remove-Item Env:TargetFrameworkRootPath -ErrorAction SilentlyContinue
    }
    else {
        $env:TargetFrameworkRootPath = $previousTargetFrameworkRootPath
    }
}