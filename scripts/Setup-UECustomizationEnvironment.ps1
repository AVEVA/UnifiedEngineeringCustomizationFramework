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
}

process {
    #region Helper Functions

    function Get-VersionParts {
        <#
        .SYNOPSIS
            Parses a version string into an array of integers.
        #>
        [CmdletBinding()]
        param (
            [Parameter(Mandatory = $true)]
            [string]$Name
        )

        try {
            $parts = $Name -split "[^0-9]+" | Where-Object { $_ -ne "" }
            @($parts | ForEach-Object { [int]$_ })
        }
        catch {
            @()
        }
    }

    function Find-RequiredFile {
        <#
        .SYNOPSIS
            Locates a required file within a directory tree.
        #>
        [CmdletBinding()]
        param (
            [Parameter(Mandatory = $true)]
            [string]$RootPath,
            
            [Parameter(Mandatory = $true)]
            [string]$FileName
        )

        Write-Verbose "Searching for $FileName in $RootPath..."
        $file = Get-ChildItem -Path $RootPath -Recurse -Filter $FileName -File -ErrorAction SilentlyContinue | Select-Object -First 1
        
        if (-not $file) {
            throw "Required file '$FileName' not found in '$RootPath'"
        }
        
        Write-Verbose "Found: $($file.FullName)"
        return $file.FullName
    }

    function Invoke-UEUnpack {
        <#
        .SYNOPSIS
            Runs UE unpack tool and returns the latest unpacked version folder path.
        #>
        [CmdletBinding()]
        param ()

        # Validate UE CLI is available
        Write-Verbose "Checking for UE installation..."
        try {
            $null = Get-Command UE -ErrorAction Stop
        }
        catch {
            throw "UE not found. Please install AVEVA Unified Engineering."
        }

        Write-Host "Running 'UE -tool:unpack' to extract MSIX..." -ForegroundColor Cyan
        try {
            Write-Host "Executing: UE -tool:unpack" -ForegroundColor DarkGray
            & UE -tool:unpack | Out-Null
        }
        catch {
            throw "Failed to run UE unpack tool. Error: $($_.Exception.Message)"
        }

        $unpackBase = "C:\Users\Public\Documents\AVEVA\Unpack\AVEVA.UnifiedEngineering"
        if (-not (Test-Path -Path $unpackBase)) {
            throw "Expected unpack base folder not found: $unpackBase"
        }

        Write-Host "Locating latest unpacked version under $unpackBase..." -ForegroundColor Cyan
        $dirs = Get-ChildItem -Path $unpackBase -Directory -ErrorAction SilentlyContinue
        if (-not $dirs -or $dirs.Count -eq 0) {
            throw "No versioned directories found under $unpackBase"
        }

        # Sort by version using semantic-like comparison on folder name, fallback to LastWriteTime
        $dirsWithVersion = $dirs | ForEach-Object {
            [PSCustomObject]@{
                Name          = $_.Name
                Path          = $_.FullName
                VersionParts  = Get-VersionParts -Name $_.Name
                LastWriteTime = $_.LastWriteTime
            }
        }

        if ($dirsWithVersion | Where-Object { $_.VersionParts.Count -gt 0 }) {
            $latest = $dirsWithVersion | Sort-Object -Property @{
                Expression = { $_.VersionParts[0] }
                Descending = $true
            }, @{
                Expression = { $_.VersionParts[1] }
                Descending = $true
            }, @{
                Expression = { $_.VersionParts[2] }
                Descending = $true
            } -ErrorAction SilentlyContinue | Select-Object -First 1
        }
        else {
            $latest = $dirsWithVersion | Sort-Object -Property LastWriteTime -Descending | Select-Object -First 1
        }

        if (-not $latest) {

            throw "Unable to determine latest unpacked version folder."
        }
        Write-Host "Latest unpacked folder: $($latest.Path)" -ForegroundColor Green
        
        return $latest.Path
    }

    function Restore-EnvironmentVariables {
        <#
        .SYNOPSIS
            Reads environment.json and applies environment variables to user and session.
        #>
        [CmdletBinding()]
        param (
            [Parameter(Mandatory = $true)]
            [string]$ConfigPath
        )

        if (-not (Test-Path -Path $ConfigPath)) {
            throw "Environment configuration not found at: $ConfigPath"
        }

        Write-Host "Reading environment configuration from $ConfigPath..." -ForegroundColor Cyan
        $configData = Get-Content -Path $ConfigPath -Raw | ConvertFrom-Json

        Write-Host "Applying environment variables to current user and session..." -ForegroundColor Cyan
        foreach ($key in $configData.PSObject.Properties.Name) {
            $value = $configData.$key
            Write-Verbose "Setting $key = $value"
            [Environment]::SetEnvironmentVariable($key, [string]$value, "User")
            Set-Item -Path "Env:$key" -Value ([string]$value)
        }
        Write-Host "Environment variables restored successfully." -ForegroundColor Green
    }

    #endregion

    #region Main Logic

    $samplesFolder = Join-Path -Path $CustomizationRootDir -ChildPath "samples\"
    $addinsFolder = Join-Path -Path $CustomizationRootDir -ChildPath "addins\"
    $configPath = Join-Path -Path $CustomizationRootDir -ChildPath "environment.json"

    # Check if environment already exists
    $envExists = (Test-Path $samplesFolder) -and (Test-Path $addinsFolder) -and (Test-Path $configPath)

    if ($envExists -and -not $Force) {
        Write-Host "Existing customization environment detected." -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Options:"
        Write-Host "  1) Re-establish environment (restore variables from existing configuration)"
        Write-Host "  2) Full setup (clean and rebuild everything)"
        Write-Host ""
        $choice = Read-Host "Select option (1 or 2)"

        if ($choice -eq "1") {
            Restore-EnvironmentVariables -ConfigPath $configPath
            Write-Host "Finished." -ForegroundColor Green
            exit 0
        }
        elseif ($choice -eq "2") {
            Write-Host "Proceeding with full setup..." -ForegroundColor Cyan
            $cleanupScriptPath = Join-Path -Path $PSScriptRoot -ChildPath "Clear-UECustomizationEnvironment.ps1"
            & $cleanupScriptPath -Force
        }
        else {
            throw "Invalid option. Please select 1 or 2."
        }
    }
    elseif ($envExists -and $Force) {
        Write-Verbose "Force parameter specified, cleaning up existing environment..."
        $cleanupScriptPath = Join-Path -Path $PSScriptRoot -ChildPath "Clear-UECustomizationEnvironment.ps1"
        & $cleanupScriptPath -Force
    }

    #endregion

    #region Directory Setup
    Write-Host "Setting up customization environment..." -ForegroundColor Cyan
    Write-Host "Creating directory at $samplesFolder..." -ForegroundColor Cyan
    New-Item -Path $samplesFolder -ItemType Directory | Out-Null
    Write-Host "Creating directory at $addinsFolder..." -ForegroundColor Cyan
    New-Item -Path $addinsFolder -ItemType Directory | Out-Null
    #endregion


    #region UE Unpack and Binary Setup

    $latestUnpackPath = Invoke-UEUnpack

    $configData = [ordered]@{
        CAF_ADDINS_PATH                    = $addinsFolder
        CAF_UIC_PATH                       = $addinsFolder
        UNIFIED_ENGINEERING_REFERENCE_PATH = $latestUnpackPath
    }

    Write-Host "Writing environment summary to $configPath..." -ForegroundColor Cyan
    $configData | ConvertTo-Json | Set-Content -Path $configPath -Encoding utf8

    # Set environment variables for user scope and current session
    Write-Host "Applying environment variables to current user and session..." -ForegroundColor Cyan
    foreach ($kvp in $configData.GetEnumerator()) {
        Write-Verbose "Setting $($kvp.Key) = $($kvp.Value)"
        [Environment]::SetEnvironmentVariable($kvp.Key, [string]$kvp.Value, "User")
        Set-Item -Path "Env:$($kvp.Key)" -Value ([string]$kvp.Value)
    }
    Write-Host "Environment variables persisted to user profile." -ForegroundColor Green


    Write-Host "Locating required files in unpacked content..." -ForegroundColor Cyan
    $samplesZip = Find-RequiredFile -RootPath $latestUnpackPath -FileName "samples.zip"
    $designAddinsXml = Find-RequiredFile -RootPath $latestUnpackPath -FileName "DesignAddins.xml"
    $designCustomizationXml = Find-RequiredFile -RootPath $latestUnpackPath -FileName "DesignCustomization.xml"

    Write-Host "Extracting samples to $samplesFolder..." -ForegroundColor Cyan
    Expand-Archive -Path $samplesZip -DestinationPath $samplesFolder -Force
    Write-Verbose "Samples extracted successfully."

    Write-Host "Copying configuration files to addins folder..." -ForegroundColor Cyan
    Copy-Item -Path $designAddinsXml -Destination (Join-Path -Path $addinsFolder -ChildPath "DesignAddins.xml") -Force
    Copy-Item -Path $designCustomizationXml -Destination (Join-Path -Path $addinsFolder -ChildPath "DesignCustomization.xml") -Force
    Write-Verbose "Configuration files copied successfully."

    #endregion

    #region Create Add-in if specified

    if (-not [string]::IsNullOrWhiteSpace($AddinName)) {
        Write-Host "`nCreating add-in '$AddinName'..." -ForegroundColor Cyan
        $newAddinScriptPath = Join-Path -Path $PSScriptRoot -ChildPath "New-UEAddin.ps1"

        if (-not (Test-Path -Path $newAddinScriptPath)) {
            throw "New-UEAddin.ps1 script not found at: $newAddinScriptPath"
        }

        Write-Verbose "Invoking New-UEAddin script with AddinName: $AddinName"
        & $newAddinScriptPath -AddinName $AddinName
    }

    #endregion

    Write-Host "Finished." -ForegroundColor Green
}

end {
}



