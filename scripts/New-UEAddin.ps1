<#
.SYNOPSIS
    Creates a new AVEVA Unified Engineering add-in.

.DESCRIPTION
    Creates a new add-in configuration and sets up the add-in source folder by copying
    the specified template. If no template is specified, the user is prompted to choose
    from available templates in the templates folder.

.PARAMETER AddinName
    The name of the add-in to create (letters only, no spaces or special characters).

.PARAMETER Template
    The name of the template to use (e.g., "TemplateAddIn"). If not provided, the user
    will be prompted to select from available templates.

.EXAMPLE
    .\New-UEAddin.ps1 -AddinName "MyAddin"

.EXAMPLE
    .\New-UEAddin.ps1 -AddinName "MyAddin" -Template "TemplateAddIn"

#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $true)]
    [string]$AddinName,

    [Parameter(Mandatory = $false)]
    [string]$Template
)

begin {
    $ErrorActionPreference = "Stop"
    $modulePath = Join-Path -Path $PSScriptRoot -ChildPath "UECustomizationFunctions.psm1"
    Import-Module -Name $modulePath -Force -ErrorAction Stop
}

process {
    New-UEAddin -AddinName $AddinName -Template $Template
}

