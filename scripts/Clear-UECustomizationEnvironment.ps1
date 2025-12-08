<#
.SYNOPSIS
    Cleans up the UE Customization environment by removing generated folders.

.DESCRIPTION
    This script removes the samples, addins, and binaries folders from the
    customization directory. It also removes any add-in folders in the source
    directory except for the TemplateAddIn folder. It can be called standalone
    or by other scripts to prepare for a fresh setup.

.PARAMETER CustomizationRootDir
    The root customization directory where the folders to clean are located.
    Defaults to the directory containing this script.
    Example: "C:\UECustomisation"

.PARAMETER Force
    If specified, deletes the folders without prompting for confirmation.

.EXAMPLE
    .\Clear-UECustomizationEnvironment.ps1

.EXAMPLE
    .\Clear-UECustomizationEnvironment.ps1 -Force

.EXAMPLE
    .\Clear-UECustomizationEnvironment.ps1 -CustomizationRootDir "C:\UECustomisation" -Force
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$CustomizationRootDir = (Split-Path -Path $MyInvocation.MyCommand.Path -Parent | Split-Path -Parent),

    [Parameter(Mandatory = $false)]
    [switch]$Force
)

begin {
    $ErrorActionPreference = "Stop"
    # Ensure CustomizationRootDir is quoted if it contains spaces
    if ($CustomizationRootDir -match ' ') {
        $CustomizationRootDir = '"' + $CustomizationRootDir + '"'
    }
}

process {
    Write-Host "Cleaning customization environment..." -ForegroundColor Cyan
    Write-Host "Using customization directory: $CustomizationRootDir" -ForegroundColor Gray

    $samplesFolder = Join-Path -Path $CustomizationRootDir -ChildPath "samples"
    $addinsFolder = Join-Path -Path $CustomizationRootDir -ChildPath "addins"
    $binariesFolder = Join-Path -Path $CustomizationRootDir -ChildPath "binaries"
    $sourceFolder = Join-Path -Path $CustomizationRootDir -ChildPath "source"

    # Check which folders exist
    $foldersToCheck = @($samplesFolder, $addinsFolder, $binariesFolder)
    $existingFolders = @($foldersToCheck | Where-Object { Test-Path -Path $_ })

    # Check for add-in folders in source directory (excluding TemplateAddIn)
    $sourceAddInFolders = @()
    if (Test-Path -Path $sourceFolder) {
        $sourceAddInFolders = Get-ChildItem -Path $sourceFolder -Directory | Where-Object { $_.Name -ne 'TemplateAddIn' }
    }

    if ($existingFolders.Count -eq 0 -and $sourceAddInFolders.Count -eq 0) {
        Write-Host "No folders to clean. Environment is already clean." -ForegroundColor Green
        return
    }

    Write-Host "The following folders will be deleted:" -ForegroundColor Yellow
    $existingFolders | ForEach-Object { Write-Host "  - $_" -ForegroundColor Yellow }
    $sourceAddInFolders | ForEach-Object { Write-Host "  - $($_.FullName)" -ForegroundColor Yellow }

    if (-not $Force) {
        $response = Read-Host "Do you want to delete these folders? (y/n)"
        if ($response -ne 'y' -and $response -ne 'Y') {
            Write-Host "Cleanup cancelled." -ForegroundColor Yellow
            return
        }
    }

    Write-Host "Deleting folders..." -ForegroundColor Yellow
    foreach ($folder in $existingFolders) {
        try {
            Remove-Item -Path $folder -Recurse -Force
            Write-Host "  Deleted: $folder" -ForegroundColor Green
        }
        catch {
            Write-Warning "Failed to delete: $folder. Error: $($_.Exception.Message)"
        }
    }

    foreach ($folder in $sourceAddInFolders) {
        try {
            Remove-Item -Path $folder.FullName -Recurse -Force
            Write-Host "  Deleted: $($folder.FullName)" -ForegroundColor Green
        }
        catch {
            Write-Warning "Failed to delete: $($folder.FullName). Error: $($_.Exception.Message)"
        }
    }

    Write-Host "Cleanup complete." -ForegroundColor Green
}

end {
}
