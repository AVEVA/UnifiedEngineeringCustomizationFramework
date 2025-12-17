<#
.SYNOPSIS
    Runs the UECustomizationFunctions Pester test suite.

.DESCRIPTION
    Prepares the environment (installs NuGet, trusts PSGallery, installs Pester)
    and then executes all Pester tests under the Tests directory.

.PARAMETER CI
    If specified, runs in CI mode (exit code 0 = all pass, 1 = failure).

.EXAMPLE
    .\scripts\Run-Tests.ps1

.EXAMPLE
    .\scripts\Run-Tests.ps1 -CI

#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [switch]$CI
)

$ErrorActionPreference = "Stop"

Write-Host "Preparing test environment..." -ForegroundColor Cyan

# Install NuGet provider if not present
if (-not (Get-PackageProvider -Name NuGet -ListAvailable -ErrorAction SilentlyContinue)) {
    Write-Host "Installing NuGet provider..." -ForegroundColor Yellow
    Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force | Out-Null
}

# Trust PSGallery if not already trusted
$psGallery = Get-PSRepository -Name 'PSGallery' -ErrorAction SilentlyContinue
if ($psGallery -and $psGallery.InstallationPolicy -ne 'Trusted') {
    Write-Host "Trusting PSGallery..." -ForegroundColor Yellow
    Set-PSRepository -Name 'PSGallery' -InstallationPolicy Trusted
}

# Install Pester if not present
if (-not (Get-Module -ListAvailable -Name Pester)) {
    Write-Host "Installing Pester module..." -ForegroundColor Yellow
    Install-Module Pester -Scope CurrentUser -Force -AllowClobber -SkipPublisherCheck | Out-Null
}

# Force load Pester 5.0.2+ (avoid 3.4.0 from Program Files)
Remove-Module -Name Pester -ErrorAction SilentlyContinue
Import-Module -Name Pester -MinimumVersion 5.0.0 -Force

Write-Host "Running tests..." -ForegroundColor Cyan

$testsPath = $PSScriptRoot
$pesterArgs = @{
    Path = $testsPath
}

if ($CI) {
    $pesterArgs['CI'] = $true
}

$pesterResult = Invoke-Pester @pesterArgs -PassThru

if ($pesterResult.FailedCount -gt 0) {
    exit 1
}
exit 0
