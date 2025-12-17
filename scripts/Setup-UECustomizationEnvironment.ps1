<#
.SYNOPSIS
    Sets up the UE Customization environment structure and configuration.

.DESCRIPTION
    This script creates the necessary directory structure, unpacks UE MSIX files,
    and configures environment variables for AVEVA Unified Engineering add-in development.

.PARAMETER Force
    Skip cleanup confirmation prompt and automatically clean existing folders. Optional.

.EXAMPLE
    .\Setup-UECustomizationEnvironment.ps1

.EXAMPLE
    .\Setup-UECustomizationEnvironment.ps1 -Force

.EXAMPLE
    .\Setup-UECustomizationEnvironment.ps1 -Force -Verbose

#>

[CmdletBinding()]
param (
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
    $envExists = (Test-Path $samplesFolder) -or (Test-Path $addinsFolder) -or (Test-Path $configPath)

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

    Write-Host "Finished." -ForegroundColor Green
}

end {
}
