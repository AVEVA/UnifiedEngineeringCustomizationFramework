<#
.SYNOPSIS
    Sets up the UE Customization environment structure and configuration.

.DESCRIPTION
    This script creates the necessary directory structure, unpacks UE MSIX files,
    and configures environment variables for AVEVA Unified Engineering add-in development.
    If AddinName is specified, it will call the New-UEAddin script to create the add-in.

.PARAMETER AddinName
    The name of the custom add-in to create. If not provided, only the base
    environment is set up. Must contain only letters (A-Z, a-z). Optional.

.PARAMETER Force
    Skip cleanup confirmation prompt and automatically clean existing folders. Optional.

.EXAMPLE
    .\Setup-UECustomizationEnvironment.ps1

.EXAMPLE
    .\Setup-UECustomizationEnvironment.ps1 -AddinName "MyProject"

.EXAMPLE
    .\Setup-UECustomizationEnvironment.ps1 -Force -AddinName "MyProject" -Verbose

#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidatePattern('^[A-Za-z]+$')]
    [string]$AddinName,

    [Parameter(Mandatory = $false)]
    [switch]$Force
)

begin {
    $ErrorActionPreference = "Stop"
    $CustomizationRootDir = Split-Path -Path $PSScriptRoot -Parent
    $modulePath = Join-Path -Path $PSScriptRoot -ChildPath "UECustomizationFunctions.psm1"
    Import-Module -Name $modulePath -Force -ErrorAction Stop
}

process {
    $samplesFolder = Join-Path -Path $CustomizationRootDir -ChildPath "samples\"
    $addinsFolder = Join-Path -Path $CustomizationRootDir -ChildPath "addins\"
    $configPath = Join-Path -Path $CustomizationRootDir -ChildPath "environment.json"

    # Check if environment already exists
    $envExists = (Test-Path $samplesFolder) -and (Test-Path $addinsFolder) -and (Test-Path $configPath)

    if ($envExists -and -not $Force) {
        $shouldContinue = Resolve-ExistingEnvironment -ConfigPath $configPath -ScriptsPath $PSScriptRoot
        if (-not $shouldContinue) {
            return
        }
    }
    elseif ($envExists -and $Force) {
        Write-Verbose "Force parameter specified, cleaning up existing environment..."
        Invoke-EnvironmentCleanup -ScriptsPath $PSScriptRoot
    }

    Initialize-DirectoryStructure -SamplesFolder $samplesFolder -AddinsFolder $addinsFolder

    $latestUnpackPath = Invoke-UEUnpack

    Set-EnvironmentConfiguration -ConfigPath $configPath -SamplesFolder $samplesFolder -AddinsFolder $addinsFolder -UnpackPath $latestUnpackPath

    Install-UEFiles -UnpackPath $latestUnpackPath -SamplesFolder $samplesFolder -AddinsFolder $addinsFolder

    if (-not [string]::IsNullOrWhiteSpace($AddinName)) {
        $newAddinScriptPath = Join-Path -Path $PSScriptRoot -ChildPath "New-UEAddin.ps1"
        Invoke-AddinCreation -AddinName $AddinName -ScriptPath $newAddinScriptPath
    }
    Write-Host "Finished." -ForegroundColor Green
}

end {
}
