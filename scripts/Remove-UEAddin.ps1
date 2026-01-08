<#
.SYNOPSIS
    Removes an AVEVA Unified Engineering add-in configuration.

.DESCRIPTION
    This script removes an add-in configuration by:
    - Removing the entry from DesignAddins.xml
    - Removing the CustomizationFile entry from DesignCustomization.xml
    - Deleting the UIC (User Interface Customization) file for the add-in

.PARAMETER AddinName
    The name of the add-in to remove.
    Example: "MyCustomAddin"

.PARAMETER Force
    If specified, removes the add-in without prompting for confirmation.

.EXAMPLE
    .\Remove-UEAddin.ps1 -AddinName "MyCustomAddin"

#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $true)]
    [string]$AddinName,

    [Parameter(Mandatory = $false)]
    [switch]$Force
)

begin {
    $ErrorActionPreference = "Stop"
    $modulePath = Join-Path -Path $PSScriptRoot -ChildPath "UECustomizationFunctions.psm1"
    Import-Module -Name $modulePath -Force -ErrorAction Stop
}

process {
    Remove-UEAddin -AddinName $AddinName -Force:$Force
}

end {
}

