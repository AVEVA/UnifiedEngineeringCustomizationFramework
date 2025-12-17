<#
.SYNOPSIS
    Creates a new AVEVA Unified Engineering add-in.

.DESCRIPTION
    Creates a new add-in configuration and sets up the add-in source folder.

.PARAMETER AddinName
    The name of the add-in to create (letters only, no spaces or special characters).

.EXAMPLE
    .\New-UEAddin.ps1 -AddinName "MyAddin"

#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $true)]
    [string]$AddinName
)

begin {
    $ErrorActionPreference = "Stop"
    $modulePath = Join-Path -Path $PSScriptRoot -ChildPath "UECustomizationFunctions.psm1"
    Import-Module -Name $modulePath -Force -ErrorAction Stop
}

process {
    New-UEAddin -AddinName $AddinName
}

