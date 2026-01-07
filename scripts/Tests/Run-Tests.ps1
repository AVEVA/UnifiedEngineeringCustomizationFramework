<#
.SYNOPSIS
    Runs the UECustomizationFunctions Pester test suite.

.DESCRIPTION
    Prepares the environment (installs NuGet, trusts PSGallery, installs Pester)
    and then executes all Pester tests under the Tests directory.

.PARAMETER CI
    If specified, runs in CI mode (exit code 0 = all pass, 1 = failure).

.PARAMETER Quick
    Skip installing NuGet/PSGallery trust/Pester; fail fast if Pester is missing.

.EXAMPLE
    .\scripts\Run-Tests.ps1

.EXAMPLE
    .\scripts\Run-Tests.ps1 -CI

#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [switch]$CI,

    [Parameter(Mandatory = $false)]
    [switch]$Quick
)

$ErrorActionPreference = "Stop"

if (-not $Quick) {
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
}

# Force load Pester 5.0.0+ (avoid 3.x from Program Files)
Remove-Module -Name Pester -ErrorAction SilentlyContinue
try {
    Import-Module -Name Pester -MinimumVersion 5.0.0 -Force -ErrorAction Stop
}
catch {
    Write-Warning "Pester 5.0.0+ is not available. Re-run without -Quick to allow automatic installation."
    exit 1
}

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
