<#
.SYNOPSIS
    Launches AVEVA Unified Engineering with restored environment variables.

.DESCRIPTION
    Restores the customization environment variables from environment.json
    and launches the AVEVA Unified Engineering application.

.EXAMPLE
    .\Start-UE.ps1
    Launches UE with the customization environment restored.

.EXAMPLE
    .\Start-UE.ps1 -Verbose
    Launches UE with verbose output showing environment restoration details.

.NOTES
    Requires that Setup-UECustomizationEnvironment.ps1 has been run previously
    to create the environment.json configuration file.
    Requires AVEVA Unified Engineering to be installed and accessible via the UE command.
#>

[CmdletBinding()]
param()

begin {
    $ErrorActionPreference = 'Stop'
    
    # Get the directory where this script is located
    $ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
    
    # Calculate CustomizationRootDir (parent of scripts folder)
    $CustomizationRootDir = Split-Path -Parent $ScriptRoot
    
    # Import the module
    $modulePath = Join-Path -Path $ScriptRoot -ChildPath "UECustomizationFunctions.psm1"
    Import-Module -Name $modulePath -Force -ErrorAction Stop
}

process {
    # Path to environment configuration
    $configPath = Join-Path -Path $CustomizationRootDir -ChildPath "environment.json"
    
    # Restore environment variables
    if (Test-Path -Path $configPath) {
        Restore-EnvironmentVariables -ConfigPath $configPath
    }
    else {
        Write-Warning "Environment configuration not found at: $configPath"
        Write-Warning "Please run Setup-UECustomizationEnvironment.ps1 first."
        Write-Host "`nAttempting to launch UE anyway..." -ForegroundColor Yellow
    }
    
    # Check if UE is available
    Write-Verbose "Checking for UE installation..."
    try {
        $null = Get-Command UE -ErrorAction Stop
    }
    catch {
        Write-Error "UE command not found. Please install AVEVA Unified Engineering and ensure it is in your PATH."
        exit 1
    }
    
    # Launch UE
    Write-Host "`nLaunching AVEVA Unified Engineering..." -ForegroundColor Cyan
    & ue
    
    if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) {
        Write-Warning "UE exited with code $LASTEXITCODE"
        exit $LASTEXITCODE
    }
    
    exit 0
}
