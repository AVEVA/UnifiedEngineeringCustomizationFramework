<#
.SYNOPSIS
    Cleans up the UE Customization environment by removing generated folders.

.DESCRIPTION
    This script removes the addins and pmllib folders from the
    customization directory. It also removes any add-in folders in the source
    directory except for the TemplateAddIn folder. It can be called standalone
    or by other scripts to prepare for a fresh setup.

.PARAMETER Force
    If specified, deletes the folders without prompting for confirmation.

.EXAMPLE
    .\Clear-UECustomizationEnvironment.ps1

.EXAMPLE
    .\Clear-UECustomizationEnvironment.ps1 -Force

#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [switch]$Force
)

begin {
    $ErrorActionPreference = "Stop"
    $modulePath = Join-Path -Path $PSScriptRoot -ChildPath "UECustomizationFunctions.psm1"
    Import-Module -Name $modulePath -Force -ErrorAction Stop
}

process {
    Clear-UECustomizationEnvironment -Force:$Force
}

end {
}
