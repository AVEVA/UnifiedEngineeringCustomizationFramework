function Get-VersionParts {
    <#
    .SYNOPSIS
        Parses a version string into an array of integers.

    .DESCRIPTION
        Extracts numeric parts from a version string and converts them to integers.
        Returns an empty array if parsing fails.

    .PARAMETER Name
        The version string to parse (e.g., "1.2.3" or "v1.2.3.4").

    .OUTPUTS
        System.Int32[]
        Array of integers representing version parts.

    .EXAMPLE
        Get-VersionParts -Name "1.2.3"
        Returns: @(1, 2, 3)
    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [string]$Name
    )

    try {
        $parts = $Name -split "[^0-9]+" | Where-Object { $_ -ne "" }
        Write-Output @($parts | ForEach-Object { [int]$_ })
    }
    catch {
        Write-Output @()
    }
}

function Find-RequiredFile {
    <#
    .SYNOPSIS
        Locates a required file within a directory tree.

    .DESCRIPTION
        Recursively searches for a file in the specified directory tree.
        Throws a terminating error if the file is not found.

    .PARAMETER RootPath
        The root directory path to search within.

    .PARAMETER FileName
        The name of the file to locate.

    .OUTPUTS
        System.String
        The full path to the located file.

    .EXAMPLE
        Find-RequiredFile -RootPath "C:\Temp" -FileName "config.xml"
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
        $exception = [System.IO.FileNotFoundException]::new("Required file '$FileName' not found in '$RootPath'")
        $errorRecord = [System.Management.Automation.ErrorRecord]::new(
            $exception,
            'RequiredFileNotFound',
            [System.Management.Automation.ErrorCategory]::ObjectNotFound,
            $FileName
        )
        $PSCmdlet.ThrowTerminatingError($errorRecord)
    }

    Write-Verbose "Found: $($file.FullName)"
    Write-Output $file.FullName
}

function Invoke-UEUnpack {
    <#
    .SYNOPSIS
        Runs UE unpack tool and returns the latest unpacked version folder path.

    .DESCRIPTION
        Validates that the UE CLI is available, executes the UE -tool:unpack command,
        and locates the latest unpacked version folder using semantic version sorting.

    .OUTPUTS
        System.String
        The full path to the latest unpacked UE version folder.

    .EXAMPLE
        Invoke-UEUnpack

    .NOTES
        Requires AVEVA Unified Engineering to be installed and accessible via the UE command.
    #>
    [CmdletBinding()]
    param ()

    Write-Verbose "Checking for UE installation..."
    try {
        $null = Get-Command UE -ErrorAction Stop
    }
    catch {
        $exception = [System.InvalidOperationException]::new("UE not found. Please install AVEVA Unified Engineering.")
        $errorRecord = [System.Management.Automation.ErrorRecord]::new(
            $exception,
            'UENotFound',
            [System.Management.Automation.ErrorCategory]::NotInstalled,
            'UE'
        )
        $PSCmdlet.ThrowTerminatingError($errorRecord)
    }

    Write-Host "Running 'UE -tool:unpack' to extract MSIX..." -ForegroundColor Cyan
    try {
        Write-Host "Executing: UE -tool:unpack" -ForegroundColor DarkGray
        & UE -tool:unpack | Out-Null
    }
    catch {
        $errorRecord = [System.Management.Automation.ErrorRecord]::new(
            $_.Exception,
            'UEUnpackFailed',
            [System.Management.Automation.ErrorCategory]::NotSpecified,
            'UE'
        )
        $PSCmdlet.ThrowTerminatingError($errorRecord)
    }

    $unpackBase = "C:\Users\Public\Documents\AVEVA\Unpack\AVEVA.UnifiedEngineering"
    if (-not (Test-Path -Path $unpackBase)) {
        $exception = [System.IO.DirectoryNotFoundException]::new("Expected unpack base folder not found: $unpackBase")
        $errorRecord = [System.Management.Automation.ErrorRecord]::new(
            $exception,
            'UnpackBaseNotFound',
            [System.Management.Automation.ErrorCategory]::ObjectNotFound,
            $unpackBase
        )
        $PSCmdlet.ThrowTerminatingError($errorRecord)
    }

    Write-Host "Locating latest unpacked version under $unpackBase..." -ForegroundColor Cyan
    $dirs = Get-ChildItem -Path $unpackBase -Directory -ErrorAction SilentlyContinue
    if (-not $dirs -or $dirs.Count -eq 0) {
        $exception = [System.IO.DirectoryNotFoundException]::new("No versioned directories found under $unpackBase")
        $errorRecord = [System.Management.Automation.ErrorRecord]::new(
            $exception,
            'NoVersionedDirectories',
            [System.Management.Automation.ErrorCategory]::ObjectNotFound,
            $unpackBase
        )
        $PSCmdlet.ThrowTerminatingError($errorRecord)
    }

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
        $exception = [System.InvalidOperationException]::new("Unable to determine latest unpacked version folder.")
        $errorRecord = [System.Management.Automation.ErrorRecord]::new(
            $exception,
            'LatestVersionNotFound',
            [System.Management.Automation.ErrorCategory]::InvalidResult,
            $unpackBase
        )
        $PSCmdlet.ThrowTerminatingError($errorRecord)
    }
    Write-Host "Latest unpacked folder: $($latest.Path)" -ForegroundColor Green

    Write-Output $latest.Path
}

function Restore-EnvironmentVariables {
    <#
    .SYNOPSIS
        Reads environment.json and applies environment variables to user and session.

    .DESCRIPTION
        Loads environment configuration from a JSON file and applies the variables
        to both the current user scope (persisted) and the current PowerShell session.

    .PARAMETER ConfigPath
        The full path to the environment.json configuration file.

    .EXAMPLE
        Restore-EnvironmentVariables -ConfigPath "C:\config\environment.json"

    .NOTES
        This function persists environment variables to the user profile registry.
    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [string]$ConfigPath
    )

    if (-not (Test-Path -Path $ConfigPath)) {
        $exception = [System.IO.FileNotFoundException]::new("Environment configuration not found at: $ConfigPath")
        $errorRecord = [System.Management.Automation.ErrorRecord]::new(
            $exception,
            'ConfigNotFound',
            [System.Management.Automation.ErrorCategory]::ObjectNotFound,
            $ConfigPath
        )
        $PSCmdlet.ThrowTerminatingError($errorRecord)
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

function Set-EnvironmentConfiguration {
    <#
    .SYNOPSIS
        Creates and applies environment configuration.

    .DESCRIPTION
        Builds the environment configuration data structure, saves it to JSON,
        and applies the variables to both the user scope (persisted) and
        the current PowerShell session.

    .PARAMETER ConfigPath
        The full path where the environment.json configuration file will be saved.

    .PARAMETER SamplesFolder
        The path to the samples folder.

    .PARAMETER AddinsFolder
        The path to the addins folder.

    .PARAMETER UnpackPath
        The path to the unpacked UE binaries.

    .OUTPUTS
        System.Collections.Specialized.OrderedDictionary
        Returns the configuration data that was created and applied.

    .EXAMPLE
        Set-EnvironmentConfiguration -ConfigPath "C:\config\environment.json" -SamplesFolder "C:\samples" -AddinsFolder "C:\addins" -UnpackPath "C:\binaries"

    .NOTES
        This function persists environment variables to the user profile registry.
    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [string]$ConfigPath,

        [Parameter(Mandatory = $true)]
        [string]$SamplesFolder,

        [Parameter(Mandatory = $true)]
        [string]$AddinsFolder,

        [Parameter(Mandatory = $true)]
        [string]$UnpackPath
    )

    $configData = [ordered]@{
        CAF_ADDINS_PATH                    = $AddinsFolder
        CAF_UIC_PATH                       = $AddinsFolder
        UNIFIED_ENGINEERING_REFERENCE_PATH = $UnpackPath
    }

    Write-Host "Writing environment summary to $ConfigPath..." -ForegroundColor Cyan
    $configData | ConvertTo-Json | Set-Content -Path $ConfigPath -Encoding utf8

    Write-Host "Applying environment variables to current user and session..." -ForegroundColor Cyan
    foreach ($kvp in $configData.GetEnumerator()) {
        Write-Verbose "Setting $($kvp.Key) = $($kvp.Value)"
        [Environment]::SetEnvironmentVariable($kvp.Key, [string]$kvp.Value, "User")
        Set-Item -Path "Env:$($kvp.Key)" -Value ([string]$kvp.Value)
    }
    Write-Host "Environment variables persisted to user profile." -ForegroundColor Green

    Write-Output $configData
}

function Initialize-DirectoryStructure {
    <#
    .SYNOPSIS
        Creates the customization environment directory structure.

    .DESCRIPTION
        Creates the samples and addins directories required for the
        UE customization environment.

    .PARAMETER SamplesFolder
        The path to the samples folder to create.

    .PARAMETER AddinsFolder
        The path to the addins folder to create.

    .EXAMPLE
        Initialize-DirectoryStructure -SamplesFolder "C:\samples" -AddinsFolder "C:\addins"
    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [string]$SamplesFolder,

        [Parameter(Mandatory = $true)]
        [string]$AddinsFolder
    )

    Write-Host "Setting up customization environment..." -ForegroundColor Cyan
    Write-Host "Creating directory at $SamplesFolder..." -ForegroundColor Cyan
    New-Item -Path $SamplesFolder -ItemType Directory | Out-Null
    Write-Host "Creating directory at $AddinsFolder..." -ForegroundColor Cyan
    New-Item -Path $AddinsFolder -ItemType Directory | Out-Null
}

function Install-UEFiles {
    <#
    .SYNOPSIS
        Extracts samples and copies configuration files.

    .DESCRIPTION
        Locates required files (samples.zip, DesignAddins.xml, DesignCustomization.xml)
        in the unpacked UE content, extracts samples to the samples folder, and copies
        configuration files to the addins folder.

    .PARAMETER UnpackPath
        The path to the unpacked UE binaries.

    .PARAMETER SamplesFolder
        The destination path for extracted samples.

    .PARAMETER AddinsFolder
        The destination path for configuration files.

    .EXAMPLE
        Install-UEFiles -UnpackPath "C:\UE\Unpack" -SamplesFolder "C:\samples" -AddinsFolder "C:\addins"
    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [string]$UnpackPath,

        [Parameter(Mandatory = $true)]
        [string]$SamplesFolder,

        [Parameter(Mandatory = $true)]
        [string]$AddinsFolder
    )

    Write-Host "Locating required files in unpacked content..." -ForegroundColor Cyan
    $samplesZip = Find-RequiredFile -RootPath $UnpackPath -FileName "samples.zip"
    $designAddinsXml = Find-RequiredFile -RootPath $UnpackPath -FileName "DesignAddins.xml"
    $designCustomizationXml = Find-RequiredFile -RootPath $UnpackPath -FileName "DesignCustomization.xml"

    Write-Host "Extracting samples to $SamplesFolder..." -ForegroundColor Cyan
    Expand-Archive -Path $samplesZip -DestinationPath $SamplesFolder -Force
    Write-Verbose "Samples extracted successfully."

    Write-Host "Copying configuration files to addins folder..." -ForegroundColor Cyan
    Copy-Item -Path $designAddinsXml -Destination (Join-Path -Path $AddinsFolder -ChildPath "DesignAddins.xml") -Force
    Copy-Item -Path $designCustomizationXml -Destination (Join-Path -Path $AddinsFolder -ChildPath "DesignCustomization.xml") -Force
    Write-Verbose "Configuration files copied successfully."
}

function Invoke-AddinCreation {
    <#
    .SYNOPSIS
        Creates a new UE add-in using the New-UEAddin script.

    .DESCRIPTION
        Validates that the New-UEAddin.ps1 script exists and invokes it
        with the specified add-in name.

    .PARAMETER AddinName
        The name of the add-in to create.

    .PARAMETER ScriptPath
        The path to the New-UEAddin.ps1 script.

    .EXAMPLE
        Invoke-AddinCreation -AddinName "MyAddin" -ScriptPath "C:\scripts\New-UEAddin.ps1"
    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [string]$AddinName,

        [Parameter(Mandatory = $true)]
        [string]$ScriptPath
    )

    Write-Host "`nCreating add-in '$AddinName'..." -ForegroundColor Cyan

    if (-not (Test-Path -Path $ScriptPath)) {
        $exception = [System.IO.FileNotFoundException]::new("New-UEAddin.ps1 script not found at: $ScriptPath")
        $errorRecord = [System.Management.Automation.ErrorRecord]::new(
            $exception,
            'NewAddinScriptNotFound',
            [System.Management.Automation.ErrorCategory]::ObjectNotFound,
            $ScriptPath
        )
        $PSCmdlet.ThrowTerminatingError($errorRecord)
    }

    Write-Verbose "Invoking New-UEAddin script with AddinName: $AddinName"
    & $ScriptPath -AddinName $AddinName
}

function Invoke-EnvironmentCleanup {
    <#
    .SYNOPSIS
        Invokes the Clear-UECustomizationEnvironment script.

    .DESCRIPTION
        Validates that the cleanup script exists and executes it with the Force parameter.

    .PARAMETER ScriptsPath
        The path to the scripts directory containing Clear-UECustomizationEnvironment.ps1.

    .EXAMPLE
        Invoke-EnvironmentCleanup -ScriptsPath "C:\scripts"
    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [string]$ScriptsPath
    )

    $cleanupScriptPath = Join-Path -Path $ScriptsPath -ChildPath "Clear-UECustomizationEnvironment.ps1"

    if (-not (Test-Path -Path $cleanupScriptPath)) {
        $exception = [System.IO.FileNotFoundException]::new("Clear-UECustomizationEnvironment.ps1 script not found at: $cleanupScriptPath")
        $errorRecord = [System.Management.Automation.ErrorRecord]::new(
            $exception,
            'CleanupScriptNotFound',
            [System.Management.Automation.ErrorCategory]::ObjectNotFound,
            $cleanupScriptPath
        )
        $PSCmdlet.ThrowTerminatingError($errorRecord)
    }

    Write-Verbose "Invoking cleanup script: $cleanupScriptPath"
    & $cleanupScriptPath -Force
}

function Resolve-ExistingEnvironment {
    <#
    .SYNOPSIS
        Handles existing environment detection and user choice.

    .DESCRIPTION
        Detects if the customization environment already exists and prompts the user
        to either re-establish (restore variables) or perform a full setup (clean and rebuild).
        Returns $true if setup should continue, $false if already completed.

    .PARAMETER ConfigPath
        The path to the environment.json configuration file.

    .PARAMETER ScriptsPath
        The path to the scripts directory.

    .OUTPUTS
        System.Boolean
        Returns $true if full setup should proceed, $false if re-establishment was chosen.

    .EXAMPLE
        if (Resolve-ExistingEnvironment -ConfigPath "C:\config\environment.json" -ScriptsPath "C:\scripts") {
            # Continue with full setup
        }
    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [string]$ConfigPath,

        [Parameter(Mandatory = $true)]
        [string]$ScriptsPath
    )

    Write-Host "Existing customization environment detected." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Options:"
    Write-Host "  1) Re-establish environment (restore variables from existing configuration)"
    Write-Host "  2) Full setup (clean and rebuild everything)"
    Write-Host ""
    $choice = Read-Host "Select option (1 or 2)"

    if ($choice -eq "1") {
        Restore-EnvironmentVariables -ConfigPath $ConfigPath
        Write-Host "Finished." -ForegroundColor Green
        Write-Output $false
    }
    elseif ($choice -eq "2") {
        Write-Host "Proceeding with full setup..." -ForegroundColor Cyan
        Invoke-EnvironmentCleanup -ScriptsPath $ScriptsPath
        Write-Output $true
    }
    else {
        $exception = [System.ArgumentException]::new("Invalid option '$choice'. Please select 1 or 2.")
        $errorRecord = [System.Management.Automation.ErrorRecord]::new(
            $exception,
            'InvalidOption',
            [System.Management.Automation.ErrorCategory]::InvalidArgument,
            $choice
        )
        $PSCmdlet.ThrowTerminatingError($errorRecord)
    }
}

Export-ModuleMember -Function Get-VersionParts, Find-RequiredFile, Invoke-UEUnpack, Restore-EnvironmentVariables, Set-EnvironmentConfiguration, Initialize-DirectoryStructure, Install-UEFiles, Invoke-AddinCreation, Invoke-EnvironmentCleanup, Resolve-ExistingEnvironment
