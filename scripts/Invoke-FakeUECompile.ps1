#Requires -Version 7.0

[CmdletBinding()]
param(
    [string[]]$Directory = @('Examples'),
    [string]$Configuration = 'Release',
    [string]$ShimProjectsPath,
    [string]$ShimOutputPath,
    [switch]$Rebuild
)

$ErrorActionPreference = 'Stop'

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path

if (-not $ShimProjectsPath) {
    $ShimProjectsPath = Join-Path $repoRoot 'shims'
}

if (-not $ShimOutputPath) {
    $ShimOutputPath = Join-Path $ShimProjectsPath "artifacts\$Configuration"
}

$resolvedShimProjectsPath = (Resolve-Path $ShimProjectsPath).Path
$buildScriptPath = Join-Path $PSScriptRoot 'Build-AddIns.ps1'

$projects = Get-ChildItem -Path $resolvedShimProjectsPath -Filter '*.csproj' -File | Sort-Object Name
if (-not $projects) {
    throw "No shim projects found under $resolvedShimProjectsPath"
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
}