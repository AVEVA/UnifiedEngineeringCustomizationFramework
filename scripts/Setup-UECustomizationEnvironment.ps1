<#
.SYNOPSIS
    Sets up the UE Customization environment structure and configuration.

.DESCRIPTION
    This script creates the necessary directory structure, unpacks UE MSIX files,
    and configures environment variables for AVEVA Unified Engineering add-in development.
    If AddinName is specified, it will call the New-UEAddin script to create the add-in.

.PARAMETER CustomizationRootDir
    The root directory where the customization environment will be created.
    Defaults to the directory containing this script.
    Example: "C:\UECustomisation"

.PARAMETER AddinName
    The name of the custom add-in to create. If not provided, only the base
    environment is set up. Optional.

.EXAMPLE
    .\Setup-UECustomizationEnvironment.ps1

.EXAMPLE
    .\Setup-UECustomizationEnvironment.ps1 -AddinName "MyProject"

.EXAMPLE
    .\Setup-UECustomizationEnvironment.ps1 -CustomizationRootDir "C:\UECustomisation" -AddinName "MyProject"
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$CustomizationRootDir = (Split-Path -Path $MyInvocation.MyCommand.Path -Parent | Split-Path -Parent),

    [Parameter(Mandatory = $false)]
    [string]$AddinName
)

begin {
    $ErrorActionPreference = "Stop"
}

process {
    #region Helper Functions

    function New-DirectoryIfNeeded {
        <#
        .SYNOPSIS
            Creates a directory if it does not exist.
        #>
        [CmdletBinding()]
        param (
            [Parameter(Mandatory = $true)]
            [string]$Path
        )

        if (-not (Test-Path -Path $Path)) {
            New-Item -Path $Path -ItemType Directory | Out-Null
        }
    }


    function Copy-FileSafe {
        <#
        .SYNOPSIS
            Safely copies a file, ensuring the destination directory exists.
        #>
        [CmdletBinding()]
        param (
            [Parameter(Mandatory = $true)]
            [string]$Source,

            [Parameter(Mandatory = $true)]
            [string]$Dest
        )

        if (-not (Test-Path -Path $Source)) {
            throw "Missing source file: $Source"
        }
        New-DirectoryIfNeeded (Split-Path -Path $Dest -Parent)
        Copy-Item -Path $Source -Destination $Dest -Force
    }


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

    #endregion

    #region Directory Setup

    Write-Host "Setting up root directory structure..." -ForegroundColor Cyan
    Write-Host "Using customization directory: $CustomizationRootDir" -ForegroundColor Gray

    $samplesFolder = Join-Path -Path $CustomizationRootDir -ChildPath "samples"
    $addinsFolder = Join-Path -Path $CustomizationRootDir -ChildPath "addins"
    $binariesFolder = Join-Path -Path $CustomizationRootDir -ChildPath "binaries"

    # Check if any subdirectories already exist
    $foldersToCheck = @($samplesFolder, $addinsFolder, $binariesFolder)
    $existingFolders = @($foldersToCheck | Where-Object { Test-Path -Path $_ })

    if ($existingFolders.Count -gt 0) {
        # Call cleanup script
        $cleanupScriptPath = Join-Path -Path (Split-Path -Path $MyInvocation.MyCommand.Path) -ChildPath "Clear-UECustomizationEnvironment.ps1"
        if (Test-Path -Path $cleanupScriptPath) {
            & $cleanupScriptPath -CustomizationRootDir $CustomizationRootDir
        }
        else {
            # Fallback if cleanup script not found
            Write-Host "The following folders already exist:" -ForegroundColor Yellow
            $existingFolders | ForEach-Object { Write-Host "  - $_" -ForegroundColor Yellow }
            $response = Read-Host "Do you want to delete these folders and continue? (y/n)"
            if ($response -eq 'y' -or $response -eq 'Y') {
                Write-Host "Deleting existing folders..." -ForegroundColor Yellow
                $existingFolders | ForEach-Object { Remove-Item -Path $_ -Recurse -Force }
                Write-Host "Folders deleted." -ForegroundColor Green
            }
            else {
                throw "Setup aborted. Existing folders found."
            }
        }
    }

    # Ensure root directory exists
    New-DirectoryIfNeeded -Path $CustomizationRootDir

    Write-Host "Creating Samples folder at $samplesFolder..." -ForegroundColor Cyan
    New-DirectoryIfNeeded -Path $samplesFolder

    Write-Host "Creating Addins folder at $addinsFolder..." -ForegroundColor Cyan
    New-DirectoryIfNeeded -Path $addinsFolder

    Write-Host "Creating Binaries folder at $binariesFolder..." -ForegroundColor Cyan
    New-DirectoryIfNeeded -Path $binariesFolder

    #endregion

    #region Environment Variables

    Write-Host "Setting user environment variables CAF_ADDINS_PATH and CAF_UIC_PATH..." -ForegroundColor Cyan
    $addinsPathValue = if ($addinsFolder.EndsWith("\")) { $addinsFolder } else { $addinsFolder + "\" }
    [Environment]::SetEnvironmentVariable("CAF_ADDINS_PATH", $addinsPathValue, "User")
    [Environment]::SetEnvironmentVariable("CAF_UIC_PATH", $addinsPathValue, "User")

    # Also set for current process so they're available immediately
    $env:CAF_ADDINS_PATH = $addinsPathValue
    $env:CAF_UIC_PATH = $addinsPathValue
    Write-Host "Environment variables set for current user and current session." -ForegroundColor Green

    #endregion

    #region UE Unpack and Binary Setup

    Write-Host "Running 'UE -tool:unpack' to extract MSIX..." -ForegroundColor Cyan
    try {
        $unpackCmd = "UE -tool:unpack"
        Write-Host "Executing: $unpackCmd" -ForegroundColor DarkGray
        & UE -tool:unpack | Out-Null
    }
    catch {
        throw "Failed to run UE unpack tool. Ensure 'UE' is in PATH and accessible. Error: $($_.Exception.Message)"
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

    $binariesDest = Join-Path -Path $CustomizationRootDir -ChildPath "binaries"
    New-DirectoryIfNeeded -Path $binariesDest
    Write-Host "Copying binaries to $binariesDest..." -ForegroundColor Cyan
    Copy-Item -Path (Join-Path -Path $latest.Path -ChildPath "*") -Destination $binariesDest -Recurse -Force

    $samplesZip = Join-Path -Path $binariesDest -ChildPath "samples.zip"
    $designAddinsXml = Join-Path -Path $binariesDest -ChildPath "DesignAddins.xml"
    $designCustomizationXml = Join-Path -Path $binariesDest -ChildPath "DesignCustomization.xml"

    foreach ($f in @($samplesZip, $designAddinsXml, $designCustomizationXml)) {
        if (-not (Test-Path -Path $f)) {
            throw "Required file missing under MSIX unpack root: $f"
        }
    }

    Write-Host "Copying samples to $samplesFolder..." -ForegroundColor Cyan
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::ExtractToDirectory($samplesZip, $samplesFolder, $true)

    # Copy DesignAddins.xml and DesignCustomization.xml from MSIX unpack to addins folder
    Copy-FileSafe -Source $designAddinsXml -Dest (Join-Path -Path $addinsFolder -ChildPath "DesignAddins.xml")
    Copy-FileSafe -Source $designCustomizationXml -Dest (Join-Path -Path $addinsFolder -ChildPath "DesignCustomization.xml")

    #endregion

    #region Create Add-in if specified

    if (-not [string]::IsNullOrWhiteSpace($AddinName)) {
        Write-Host "`nCreating add-in '$AddinName'..." -ForegroundColor Cyan
        $newAddinScriptPath = Join-Path -Path (Split-Path -Path $MyInvocation.MyCommand.Path) -ChildPath "New-UEAddin.ps1"

        if (-not (Test-Path -Path $newAddinScriptPath)) {
            throw "New-UEAddin.ps1 script not found at: $newAddinScriptPath"
        }

        & $newAddinScriptPath -CustomizationRootDir $CustomizationRootDir -AddinName $AddinName
    }

    #endregion

    Write-Host "Finished." -ForegroundColor Green
}

end {
}



