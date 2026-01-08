<#
.SYNOPSIS
    Launches AVEVA Unified Engineering with restored environment variables.

.DESCRIPTION
    Restores the customization environment variables from environment.json
    and launches the AVEVA Unified Engineering application. Supports
    optionally passing through UE launch parameters for module, project,
    username, password, and mdb.

.EXAMPLE
    .\Start-UE.ps1
    Launches UE with the customization environment restored.

.EXAMPLE
    .\Start-UE.ps1 -Verbose
    Launches UE with verbose output showing environment restoration details.

.EXAMPLE
    .\Start-UE.ps1 -Module Engineering -Project MyProject -Username user1 -Password pass123 -Mdb MyMdb
    Launches UE with the supplied module, project, username, password, and mdb values forwarded to the UE executable.

.NOTES
    Requires that Setup-UECustomizationEnvironment.ps1 has been run previously
    to create the environment.json configuration file.
    Requires AVEVA Unified Engineering to be installed and accessible via the UE command.
#>

[CmdletBinding()]
param(
    [Parameter()]
    [Alias('md')]
    [string] $Module,

    [Parameter()]
    [Alias('proj','p')]
    [string] $Project,

    [Parameter()]
    [Alias('user','u')]
    [string] $Username,

    [Parameter()]
    [Alias('pass','pw')]
    [string] $Password,

    [Parameter()]
    [Alias('m')]
    [string] $Mdb
)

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
    
    # Build optional UE launch arguments
    $ueArgs = @()
    if ($Module) { $ueArgs += "--module:$Module" }
    if ($Project) { $ueArgs += "--project:$Project" }
    if ($Username) { $ueArgs += "--username:$Username" }
    if ($Password) { $ueArgs += "--password:$Password" }
    if ($Mdb) { $ueArgs += "--mdb:$Mdb" }

    if ($ueArgs.Count -gt 0) {
        Write-Verbose "UE launch arguments: $($ueArgs -join ' ')"
    }
    
    # Launch UE
    Write-Host "`nLaunching AVEVA Unified Engineering..." -ForegroundColor Cyan
    & ue @ueArgs
    
    if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) {
        Write-Warning "UE exited with code $LASTEXITCODE"
        exit $LASTEXITCODE
    }
    
    exit 0
}
