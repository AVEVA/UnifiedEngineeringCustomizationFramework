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

function Set-EnvironmentVariableUserAndSession {
    <#
    .SYNOPSIS
        Sets an environment variable in both user and session scopes if it differs from current values.

    .DESCRIPTION
        Compares the provided value against current user and session environment variables.
        Only writes if values differ, avoiding redundant registry updates.

    .PARAMETER Name
        The name of the environment variable.

    .PARAMETER Value
        The value to set.
    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)] [string]$Name,
        [Parameter(Mandatory = $true)] [string]$Value
    )

    $currentUserValue = [Environment]::GetEnvironmentVariable($Name, "User")
    if ($currentUserValue -ne $Value) {
        [Environment]::SetEnvironmentVariable($Name, $Value, "User")
        Write-Host "Set user env $Name to $Value"
    }
    else {
        Write-Host "User env $Name already set; skipping write"
    }

    $currentSessionValue = (Get-Item -Path "Env:$Name" -ErrorAction SilentlyContinue).Value
    if ($currentSessionValue -ne $Value) {
        Set-Item -Path "Env:$Name" -Value $Value
        Write-Host "Set session env $Name to $Value"
    }
    else {
        Write-Host "Session env $Name already set; skipping write"
    }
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
    $keys = $configData.PSObject.Properties.Name
    foreach ($key in $keys) {
        $value = [string]$configData.$key
        Set-EnvironmentVariableUserAndSession -Name $key -Value $value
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

    .PARAMETER PmlLibFolder
        The path to the pmllib folder.

    .PARAMETER UnpackPath
        The path to the unpacked UE binaries.


    .OUTPUTS
        System.Collections.Specialized.OrderedDictionary
        Returns the configuration data that was created and applied.

    .EXAMPLE
        Set-EnvironmentConfiguration -ConfigPath "C:\config\environment.json" -SamplesFolder "C:\samples" -AddinsFolder "C:\addins" -PmlLibFolder "C:\pmllib" -UnpackPath "C:\binaries"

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
        [string]$PmlLibFolder,

        [Parameter(Mandatory = $true)]
        [string]$UnpackPath

    )

    $configData = [ordered]@{
        CAF_ADDINS_PATH                    = $AddinsFolder
        CAF_UIC_PATH                       = $AddinsFolder
        PMLLIB_PATH                        = $PmlLibFolder
        UNIFIED_ENGINEERING_REFERENCE_PATH = $UnpackPath
    }

    Write-Host "Writing environment summary to $ConfigPath..." -ForegroundColor Cyan
    $configData | ConvertTo-Json | Set-Content -Path $ConfigPath -Encoding utf8

    Write-Host "Applying environment variables to current user and session..." -ForegroundColor Cyan
    $entries = $configData.GetEnumerator()
    foreach ($kvp in $entries) {
        $key = $kvp.Key
        $value = [string]$kvp.Value
        Set-EnvironmentVariableUserAndSession -Name $key -Value $value
    }
    Write-Host "Environment variables persisted to user profile." -ForegroundColor Green

    Write-Output $configData
}

function Initialize-DirectoryStructure {
    <#
    .SYNOPSIS
        Creates the customization environment directory structure.

    .DESCRIPTION
        Creates the samples, addins, and pmllib directories required for the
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
    
    # Create pmllib directory structure
    $rootDir = Split-Path -Path $SamplesFolder -Parent
    $pmlLibRoot = Join-Path -Path $rootDir -ChildPath "pmllib"
    Write-Host "Creating directory at $pmlLibRoot..." -ForegroundColor Cyan
    New-Item -Path $pmlLibRoot -ItemType Directory | Out-Null
    Write-Host "Creating PML library subdirectories..." -ForegroundColor Cyan
    New-Item -Path (Join-Path -Path $pmlLibRoot -ChildPath "forms") -ItemType Directory | Out-Null
    New-Item -Path (Join-Path -Path $pmlLibRoot -ChildPath "functions") -ItemType Directory | Out-Null
    New-Item -Path (Join-Path -Path $pmlLibRoot -ChildPath "objects") -ItemType Directory | Out-Null
}

function Update-SampleCsprojReferences {
    <#
    .SYNOPSIS
        Updates .csproj files to include UNIFIED_ENGINEERING_REFERENCE_PATH and PostBuildEvent.

    .DESCRIPTION
        Finds all .csproj files in the specified folder and adds PropertyGroups for
        ReferencePath pointing to $(UNIFIED_ENGINEERING_REFERENCE_PATH) and a
        PostBuildEvent to copy the output DLL to the addins folder.

    .PARAMETER SamplesFolder
        The path to the folder containing .csproj files to update.

    .EXAMPLE
        Update-SampleCsprojReferences -SamplesFolder "C:\samples"
    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [string]$SamplesFolder
    )

    Write-Host "Updating .csproj files in samples..." -ForegroundColor Cyan
    $csprojFiles = Get-ChildItem -Path $SamplesFolder -Filter "*.csproj" -Recurse -File
    foreach ($csprojFile in $csprojFiles) {
        # Ensure the file is writable (samples can extract as read-only).
        if ($csprojFile.IsReadOnly) {
            Set-ItemProperty -Path $csprojFile.FullName -Name IsReadOnly -Value $false
        }

        $csprojXml = New-Object System.Xml.XmlDocument
        $csprojXml.PreserveWhitespace = $false
        $csprojXml.Load($csprojFile.FullName)

        $nsUri = $csprojXml.DocumentElement.NamespaceURI
        $propertyGroupPath = "/*[local-name()='Project']/*[local-name()='PropertyGroup']"

        # Add ReferencePath as the first PropertyGroup
        $existingRefPath = $csprojXml.SelectSingleNode("$propertyGroupPath/*[local-name()='ReferencePath' and contains(., 'UNIFIED_ENGINEERING_REFERENCE_PATH')]")
        if (-not $existingRefPath) {
            $newPropertyGroup = if ($nsUri) { $csprojXml.CreateElement("PropertyGroup", $nsUri) } else { $csprojXml.CreateElement("PropertyGroup") }
            $refPathNode = if ($nsUri) { $csprojXml.CreateElement("ReferencePath", $nsUri) } else { $csprojXml.CreateElement("ReferencePath") }
            $refPathNode.InnerText = '$(UNIFIED_ENGINEERING_REFERENCE_PATH)'
            $newPropertyGroup.AppendChild($refPathNode) | Out-Null
            
            # Insert as the first PropertyGroup (after Import elements)
            $firstPropertyGroup = $csprojXml.SelectSingleNode($propertyGroupPath)
            if ($firstPropertyGroup) {
                $firstPropertyGroup.ParentNode.InsertBefore($newPropertyGroup, $firstPropertyGroup) | Out-Null
            }
            else {
                $csprojXml.DocumentElement.AppendChild($newPropertyGroup) | Out-Null
            }
        }

        # Add PostBuildEvent at the very bottom (before closing Project tag)
        $existingPostBuild = $csprojXml.SelectSingleNode("$propertyGroupPath/*[local-name()='PostBuildEvent' and contains(., 'CAF_ADDINS_PATH')]")
        if (-not $existingPostBuild) {
            $postBuildPropertyGroup = if ($nsUri) { $csprojXml.CreateElement("PropertyGroup", $nsUri) } else { $csprojXml.CreateElement("PropertyGroup") }
            $postBuildNode = if ($nsUri) { $csprojXml.CreateElement("PostBuildEvent", $nsUri) } else { $csprojXml.CreateElement("PostBuildEvent") }
            $postBuildNode.InnerText = 'copy /Y "$(TargetPath)" "$(CAF_ADDINS_PATH)$(TargetFileName)"'
            $postBuildPropertyGroup.AppendChild($postBuildNode) | Out-Null
            $csprojXml.DocumentElement.AppendChild($postBuildPropertyGroup) | Out-Null
        }

        # Save with proper formatting
        $xmlWriterSettings = New-Object System.Xml.XmlWriterSettings
        $xmlWriterSettings.Indent = $true
        $xmlWriterSettings.IndentChars = "  "
        $xmlWriterSettings.NewLineOnAttributes = $false
        $xmlWriterSettings.OmitXmlDeclaration = $false
        $xmlWriterSettings.Encoding = [System.Text.Encoding]::UTF8
        
        $xmlWriter = [System.Xml.XmlWriter]::Create($csprojFile.FullName, $xmlWriterSettings)
        $csprojXml.WriteTo($xmlWriter)
        $xmlWriter.Flush()
        $xmlWriter.Close()
        
        Write-Verbose "Updated: $($csprojFile.Name)"
    }
}

function Install-UEFiles {
    <#
    .SYNOPSIS
        Extracts samples and copies configuration files.

    .DESCRIPTION
        Locates required files (samples.zip and XML configuration files matching *Addins.xml
        or *Customization*.xml) in the unpacked UE content, extracts samples to the samples 
        folder, and copies all matching configuration files to the addins folder.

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

    Write-Host "Extracting samples to $SamplesFolder..." -ForegroundColor Cyan
    Expand-Archive -Path $samplesZip -DestinationPath $SamplesFolder -Force
    Write-Verbose "Samples extracted successfully."

    Update-SampleCsprojReferences -SamplesFolder $SamplesFolder

    Write-Host "Copying configuration files to addins folder..." -ForegroundColor Cyan
    
    # Find all XML files matching *Addins.xml or *Customization*.xml patterns
    $addinsFiles = Get-ChildItem -Path $UnpackPath -Recurse -Filter "*Addins.xml" -File -ErrorAction SilentlyContinue
    $customizationFiles = Get-ChildItem -Path $UnpackPath -Recurse -Filter "*Customization.xml" -File -ErrorAction SilentlyContinue
    
    $allConfigFiles = @($addinsFiles) + @($customizationFiles)
    
    if ($allConfigFiles.Count -eq 0) {
        Write-Warning "No configuration files matching *Addins.xml or *Customization.xml found in $UnpackPath"
    }
    else {
        foreach ($configFile in $allConfigFiles) {
            $destination = Join-Path -Path $AddinsFolder -ChildPath $configFile.Name
            Copy-Item -Path $configFile.FullName -Destination $destination -Force
            Write-Verbose "Copied: $($configFile.Name)"
        }
        Write-Host "Copied $($allConfigFiles.Count) configuration file(s) successfully." -ForegroundColor Green
    }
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

        function Clear-UECustomizationEnvironment {
            <#
            .SYNOPSIS
                Cleans up the UE customization environment folders.

            .DESCRIPTION
                Deletes the samples, addins, and pmllib folders. The source folder containing
                custom add-in projects is preserved; use Remove-UEAddin to delete
                individual add-ins. Prompts unless -Force is provided.

            .PARAMETER Force
                If specified, deletes without confirmation.

            .OUTPUTS
                System.Void
            #>
            [CmdletBinding()]
            param (
                [Parameter(Mandatory = $false)]
                [switch]$Force
            )

            $CustomizationRootDir = Split-Path -Path $PSScriptRoot -Parent
            Write-Host "Cleaning customization environment..." -ForegroundColor Cyan
            Write-Host "Using customization directory: $CustomizationRootDir" -ForegroundColor Gray

            $samplesFolder = Join-Path -Path $CustomizationRootDir -ChildPath "samples"
            $addinsFolder = Join-Path -Path $CustomizationRootDir -ChildPath "addins"
            $pmlLibFolder = Join-Path -Path $CustomizationRootDir -ChildPath "pmllib"
            $configPath = Join-Path -Path $CustomizationRootDir -ChildPath "environment.json"

            $foldersToCheck = @($samplesFolder, $addinsFolder, $pmlLibFolder)
            $existingFolders = @($foldersToCheck | Where-Object { Test-Path -Path $_ })
            $configExists = Test-Path -Path $configPath

            if ($existingFolders.Count -eq 0 -and -not $configExists) {
                Write-Host "No folders to clean. Environment is already clean." -ForegroundColor Green
                return
            }

            $foldersToDelete = @()
            $deleteConfig = $false
            foreach ($folder in $existingFolders) {
                if ($Force) {
                    $foldersToDelete += $folder
                    continue
                }

                $folderName = Split-Path -Path $folder -Leaf
                $prompt = "Delete folder '$folderName' at '$folder'? (y/n)"
                $response = Read-Host $prompt
                if ($response -eq 'y' -or $response -eq 'Y') {
                    $foldersToDelete += $folder
                }
            }

            if ($configExists) {
                if ($Force) {
                    $deleteConfig = $true
                }
                else {
                    $prompt = "Delete environment configuration file at '$configPath'? (y/n)"
                    $response = Read-Host $prompt
                    if ($response -eq 'y' -or $response -eq 'Y') {
                        $deleteConfig = $true
                    }
                }
            }

            if ($foldersToDelete.Count -eq 0 -and -not $deleteConfig) {
                Write-Host "No folders selected for deletion. Cleanup cancelled." -ForegroundColor Yellow
                return
            }

            if ($foldersToDelete.Count -gt 0) {
                Write-Host "Deleting folders..." -ForegroundColor Yellow
                foreach ($folder in $foldersToDelete) {
                    try {
                        Remove-Item -Path $folder -Recurse -Force
                        Write-Host "  Deleted: $folder" -ForegroundColor Green
                    }
                    catch {
                        Write-Warning "Failed to delete: $folder. Error: $($_.Exception.Message)"
                    }
                }
            }

            if ($deleteConfig) {
                Write-Host "Removing environment configuration file..." -ForegroundColor Cyan
                Remove-Item -Path $configPath -Force -ErrorAction SilentlyContinue
                Write-Host "Environment configuration file removed." -ForegroundColor Green
            }

            Write-Host "Cleanup complete." -ForegroundColor Green
        }

        function Add-UEAddinStringEntry {
            [CmdletBinding()]
            param (
                [Parameter(Mandatory = $true)]
                [xml]$XmlDoc,

                [Parameter(Mandatory = $true)]
                [string]$Value
            )
            $strings = $XmlDoc.SelectNodes("//string")
            foreach ($s in $strings) {
                if ($s.InnerText -eq $Value) { return }
            }
            $newNode = $XmlDoc.CreateElement("string")
            $newNode.InnerText = $Value
            $XmlDoc.DocumentElement.AppendChild($newNode) | Out-Null
        }

        function Add-UECustomizationFileEntry {
            [CmdletBinding()]
            param (
                [Parameter(Mandatory = $true)]
                [xml]$XmlDoc,

                [Parameter(Mandatory = $true)]
                [string]$Name,

                [Parameter(Mandatory = $true)]
                [string]$Path
            )
            $nodes = $XmlDoc.SelectNodes("//UICustomizationFiles/CustomizationFile")
            foreach ($n in $nodes) {
                if ($n.GetAttribute("Name") -eq $Name -and $n.GetAttribute("Path") -eq $Path) { return }
            }
            $container = $XmlDoc.SelectSingleNode("//UICustomizationFiles")
            if (-not $container) {
                $container = $XmlDoc.CreateElement("UICustomizationFiles")
                $XmlDoc.DocumentElement.AppendChild($container) | Out-Null
            }
            $newNode = $XmlDoc.CreateElement("CustomizationFile")
            $newNode.SetAttribute("Name", $Name)
            $newNode.SetAttribute("Path", $Path)
            $container.AppendChild($newNode) | Out-Null
        }

        function Copy-UEAddinTemplate {
            [CmdletBinding()]
            param (
                [Parameter(Mandatory = $true)] [string]$AddinName,
                [Parameter(Mandatory = $true)] [string]$Template,
                [Parameter(Mandatory = $true)] [string]$CustomizationRootDir
            )

            $templatesDir = Join-Path -Path $CustomizationRootDir -ChildPath "templates"
            $sourceTemplateDir = Join-Path -Path $templatesDir -ChildPath $Template

            if (-not (Test-Path -Path $templatesDir)) {
                $exception = [System.IO.DirectoryNotFoundException]::new("Templates folder not found at: $templatesDir")
                $errorRecord = [System.Management.Automation.ErrorRecord]::new(
                    $exception,
                    'TemplatesFolderMissing',
                    [System.Management.Automation.ErrorCategory]::ObjectNotFound,
                    $templatesDir
                )
                $PSCmdlet.ThrowTerminatingError($errorRecord)
            }

            if (-not (Test-Path -Path $sourceTemplateDir)) {
                $exception = [System.IO.DirectoryNotFoundException]::new("Template folder not found at: $sourceTemplateDir")
                $errorRecord = [System.Management.Automation.ErrorRecord]::new(
                    $exception,
                    'TemplateFolderMissing',
                    [System.Management.Automation.ErrorCategory]::ObjectNotFound,
                    $sourceTemplateDir
                )
                $PSCmdlet.ThrowTerminatingError($errorRecord)
            }

            # Detect UIC presence before copying
            $templateUicFiles = Get-ChildItem -Path $sourceTemplateDir -Filter "*.uic" -File -ErrorAction SilentlyContinue
            $hasUicFile = $templateUicFiles.Count -gt 0

            Write-Host "Copying template and renaming to '$AddinName'..." -ForegroundColor Cyan
            $targetAddinDir = Join-Path -Path $CustomizationRootDir -ChildPath "source/$AddinName"

            $excludeDirs = @('bin', 'obj', '.vs', 'logs', 'log')
            $excludeFiles = @('*.user', '*.suo', '*.rsuser', '*.userprefs', '*.pdb', '*.ipdb', '*.iobj', '*.obj', '*.pch', '*.log', '*.tlog', '*.tmp', '*.cache', '*.ilk')
            $xdArgs = $excludeDirs | ForEach-Object { '/XD', $_ }
            $xfArgs = $excludeFiles | ForEach-Object { '/XF', $_ }
            $robocopyArgs = @($sourceTemplateDir, $targetAddinDir, '/E', '/NFL', '/NDL', '/NJH', '/NJS', '/NC', '/NS', '/R:2', '/W:1') + $xdArgs + $xfArgs
            & robocopy @robocopyArgs | Out-Null
            $rc = $LASTEXITCODE
            if ($rc -ge 8) {
                $exception = [System.InvalidOperationException]::new("Robocopy failed with exit code $rc while copying template.")
                $errorRecord = [System.Management.Automation.ErrorRecord]::new(
                    $exception,
                    'RobocopyFailed',
                    [System.Management.Automation.ErrorCategory]::InvalidOperation,
                    $rc
                )
                $PSCmdlet.ThrowTerminatingError($errorRecord)
            }

            $itemsToRename = Get-ChildItem -Path $targetAddinDir -Recurse -Force | Where-Object { $_.Name -like "*$Template*" }
            foreach ($item in $itemsToRename) {
                $newName = $item.Name -replace [regex]::Escape($Template), $AddinName
                Rename-Item -Path $item.FullName -NewName $newName -Force
            }

            $filesToEdit = Get-ChildItem -Path $targetAddinDir -Recurse -File -Force
            foreach ($file in $filesToEdit) {
                (Get-Content $file.FullName -Raw) -replace [regex]::Escape($Template), $AddinName | Set-Content $file.FullName -Encoding UTF8
            }

            return [pscustomobject]@{
                HasUicFile = $hasUicFile
            }
        }

        function Update-UEAddinUICEntries {
            [CmdletBinding()]
            param (
                [Parameter(Mandatory = $true)] [string]$AddinName,
                [Parameter(Mandatory = $true)] [string]$CustomizationRootDir,
                [Parameter(Mandatory = $true)] [bool]$HasUicFile,
                [Parameter(Mandatory = $false)] [string]$Module
            )

            if (-not $HasUicFile) {
                Write-Host "Template does not contain UI customization file, skipping module selection and addins/customization updates." -ForegroundColor Gray
                return
            }

            $addinsFolder = Join-Path -Path $CustomizationRootDir -ChildPath "addins"
            if (-not (Test-Path -Path $addinsFolder)) {
                $exception = [System.IO.DirectoryNotFoundException]::new("Addins folder not found at: $addinsFolder. Run setup first.")
                $errorRecord = [System.Management.Automation.ErrorRecord]::new(
                    $exception,
                    'AddinsFolderMissing',
                    [System.Management.Automation.ErrorCategory]::ObjectNotFound,
                    $addinsFolder
                )
                $PSCmdlet.ThrowTerminatingError($errorRecord)
            }

            if ([string]::IsNullOrWhiteSpace($Module)) {
                Write-Host "Available modules:" -ForegroundColor Cyan
                Write-Host "1. Model"
                Write-Host "2. Engineering"
                Write-Host "3. EngineeringConfiguration"
                Write-Host "4. Isodraft"
                Write-Host "5. Draw"
                Write-Host "6. Paragon"
                Write-Host "7. Spooler"
                Write-Host "8. Monitor"

                $selection = Read-Host "Select a module (enter number)"

                $moduleMap = @{
                    '1' = 'Model'
                    '2' = 'Engineering'
                    '3' = 'EngineeringConfiguration'
                    '4' = 'Isodraft'
                    '5' = 'Draw'
                    '6' = 'Paragon'
                    '7' = 'Spooler'
                    '8' = 'Monitor'
                }

                if (-not $moduleMap.ContainsKey($selection)) {
                    $exception = [System.ArgumentException]::new("Invalid selection. Please select a number between 1 and 8.")
                    $errorRecord = [System.Management.Automation.ErrorRecord]::new(
                        $exception,
                        'InvalidModuleSelection',
                        [System.Management.Automation.ErrorCategory]::InvalidArgument,
                        $selection
                    )
                    $PSCmdlet.ThrowTerminatingError($errorRecord)
                }

                $Module = $moduleMap[$selection]
                Write-Host "Selected module: $Module" -ForegroundColor Green
            }

            $moduleFileMap = @{
                'Model' = 'Design'
                'Engineering' = 'Tags'
                'EngineeringConfiguration' = 'Configuration'
                'Isodraft' = 'Isodraft'
                'Draw' = 'Draw'
                'Paragon' = 'Paragon'
                'Spooler' = 'Spooler'
                'Monitor' = 'Monitor'
            }

            $filePrefix = $moduleFileMap[$Module]
            Write-Host "Using module: $Module (files: $filePrefix)" -ForegroundColor Cyan

            $addInsXmlPath = Join-Path -Path $addinsFolder -ChildPath "${filePrefix}Addins.xml"
            if (-not (Test-Path -Path $addInsXmlPath)) {
                $exception = [System.IO.FileNotFoundException]::new("${filePrefix}Addins.xml not found at: $addInsXmlPath")
                $errorRecord = [System.Management.Automation.ErrorRecord]::new(
                    $exception,
                    'AddinsXmlMissing',
                    [System.Management.Automation.ErrorCategory]::ObjectNotFound,
                    $addInsXmlPath
                )
                $PSCmdlet.ThrowTerminatingError($errorRecord)
            }
            [xml]$addInsXml = Get-Content -Path $addInsXmlPath
            Write-Host "Updating ${filePrefix}Addins.xml entries for '$AddinName'..." -ForegroundColor Cyan
            Add-UEAddinStringEntry -XmlDoc $addInsXml -Value $AddinName
            $addInsXml.Save($addInsXmlPath)

            $customizationXmlPath = Join-Path -Path $addinsFolder -ChildPath "${filePrefix}Customization.xml"
            if (-not (Test-Path -Path $customizationXmlPath)) {
                $exception = [System.IO.FileNotFoundException]::new("${filePrefix}Customization.xml not found at: $customizationXmlPath")
                $errorRecord = [System.Management.Automation.ErrorRecord]::new(
                    $exception,
                    'CustomizationXmlMissing',
                    [System.Management.Automation.ErrorCategory]::ObjectNotFound,
                    $customizationXmlPath
                )
                $PSCmdlet.ThrowTerminatingError($errorRecord)
            }
            [xml]$customizationXml = Get-Content -Path $customizationXmlPath
            $uicPath = Join-Path -Path $addinsFolder -ChildPath "$AddinName.uic"
            Add-UECustomizationFileEntry -XmlDoc $customizationXml -Name $AddinName -Path $uicPath
            $customizationXml.Save($customizationXmlPath)
        }

        function New-UEAddin {
            <#
            .SYNOPSIS
                Creates a new UE add-in (XML entries, UIC file, and source copy).

            .PARAMETER AddinName
                The name of the add-in (letters only).

            .PARAMETER Template
                The name of the template to use. If not provided, the user will be 
                prompted to select from available templates.
            .PARAMETER Module
                The module to create the add-in for. Valid values are: Model, Engineering, EngineeringConfiguration,
                Isodraft, Draw, Paragon, Spooler, or Monitor. If not provided, the user will be prompted.


            .PARAMETER Force
                If set, skips confirmations where applicable.
            #>
            [CmdletBinding()]
            param (
                [Parameter(Mandatory = $true)]
                [string]$AddinName,

                [Parameter(Mandatory = $false)]
                [string]$Template,
                [Parameter(Mandatory = $false)]
                [ValidateSet('Model', 'Engineering', 'EngineeringConfiguration', 'Isodraft', 'Draw', 'Paragon', 'Spooler', 'Monitor')]
                [string]$Module,


                [Parameter(Mandatory = $false)]
                [string]$CustomizationRootDirOverride,

                [Parameter(Mandatory = $false)]
                [switch]$Force
            )

            if ($AddinName -notmatch '^[A-Za-z]+$') {
                $exception = [System.ArgumentException]::new("AddinName must only contain letters A-Z or a-z, with no spaces or special characters.")
                $errorRecord = [System.Management.Automation.ErrorRecord]::new(
                    $exception,
                    'InvalidAddinName',
                    [System.Management.Automation.ErrorCategory]::InvalidArgument,
                    $AddinName
                )
                $PSCmdlet.ThrowTerminatingError($errorRecord)
            }

            $CustomizationRootDir = if ([string]::IsNullOrWhiteSpace($CustomizationRootDirOverride)) { Split-Path -Path $PSScriptRoot -Parent } else { $CustomizationRootDirOverride }
            Write-Host "Using customization directory: $CustomizationRootDir" -ForegroundColor Gray

            Write-Host "Selecting template..." -ForegroundColor Cyan
            $templatesDir = Join-Path -Path $CustomizationRootDir -ChildPath "templates"

            # If template not specified, prompt user to select
            if ([string]::IsNullOrWhiteSpace($Template)) {
                $availableTemplates = @(Get-ChildItem -Path $templatesDir -Directory -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name)
                if ($availableTemplates.Count -eq 0) {
                    $exception = [System.IO.DirectoryNotFoundException]::new("No templates found in: $templatesDir")
                    $errorRecord = [System.Management.Automation.ErrorRecord]::new(
                        $exception,
                        'NoTemplatesAvailable',
                        [System.Management.Automation.ErrorCategory]::ObjectNotFound,
                        $templatesDir
                    )
                    $PSCmdlet.ThrowTerminatingError($errorRecord)
                }

                Write-Host "Available templates:" -ForegroundColor Cyan
                for ($i = 0; $i -lt $availableTemplates.Count; $i++) { Write-Host "$($i + 1). $($availableTemplates[$i])" }
                $selection = Read-Host "Select a template (enter number)"
                if (-not [int]::TryParse($selection, [ref]$null) -or $selection -lt 1 -or $selection -gt $availableTemplates.Count) {
                    $exception = [System.ArgumentException]::new("Invalid selection. Please select a number between 1 and $($availableTemplates.Count).")
                    $errorRecord = [System.Management.Automation.ErrorRecord]::new(
                        $exception,
                        'InvalidTemplateSelection',
                        [System.Management.Automation.ErrorCategory]::InvalidArgument,
                        $selection
                    )
                    $PSCmdlet.ThrowTerminatingError($errorRecord)
                }
                $Template = $availableTemplates[$selection - 1]
                Write-Host "Selected template: $Template" -ForegroundColor Green
            }

            $copyResult = Copy-UEAddinTemplate -AddinName $AddinName -Template $Template -CustomizationRootDir $CustomizationRootDir
            Update-UEAddinUICEntries -AddinName $AddinName -CustomizationRootDir $CustomizationRootDir -HasUicFile $copyResult.HasUicFile -Module $Module

            Write-Host "Add-in '$AddinName' created successfully." -ForegroundColor Green
        }

        function Remove-UEAddinStringEntry {
            [CmdletBinding()]
            param (
                [Parameter(Mandatory = $true)]
                [xml]$XmlDoc,

                [Parameter(Mandatory = $true)]
                [string]$Value
            )
            $strings = $XmlDoc.SelectNodes("//string")
            foreach ($s in $strings) {
                if ($s.InnerText -eq $Value) {
                    $s.ParentNode.RemoveChild($s) | Out-Null
                    return $true
                }
            }
            return $false
        }

        function Remove-UECustomizationFileEntry {
            [CmdletBinding()]
            param (
                [Parameter(Mandatory = $true)]
                [xml]$XmlDoc,

                [Parameter(Mandatory = $true)]
                [string]$Name
            )
            $nodes = $XmlDoc.SelectNodes("//UICustomizationFiles/CustomizationFile")
            foreach ($n in $nodes) {
                if ($n.GetAttribute("Name") -eq $Name) {
                    $n.ParentNode.RemoveChild($n) | Out-Null
                    return $true
                }
            }
            return $false
        }

        function Remove-UEAddin {
            <#
            .SYNOPSIS
                Removes UE add-in entries and files.

            .PARAMETER AddinName
                The add-in name to remove.

            .PARAMETER Force
                Skip confirmation.
            #>
            [CmdletBinding()]
            param (
                [Parameter(Mandatory = $true)]
                [string]$AddinName,

                [Parameter(Mandatory = $false)]
                [switch]$Force
            )

            if ($AddinName -notmatch '^[A-Za-z]+$') {
                $exception = [System.ArgumentException]::new("AddinName must only contain letters A-Z or a-z, with no spaces or special characters.")
                $errorRecord = [System.Management.Automation.ErrorRecord]::new(
                    $exception,
                    'InvalidAddinName',
                    [System.Management.Automation.ErrorCategory]::InvalidArgument,
                    $AddinName
                )
                $PSCmdlet.ThrowTerminatingError($errorRecord)
            }

            $CustomizationRootDir = Split-Path -Path $PSScriptRoot -Parent
            Write-Host "Removing add-in '$AddinName'..." -ForegroundColor Cyan
            Write-Host "Using customization directory: $CustomizationRootDir" -ForegroundColor Gray

            $addinsFolder = Join-Path -Path $CustomizationRootDir -ChildPath "addins"
            if (-not (Test-Path -Path $addinsFolder)) {
                Write-Warning "Addins folder not found at: $addinsFolder"
            }

            if (-not $Force) {
                $response = Read-Host "Are you sure you want to remove add-in '$AddinName'? (y/n)"
                if ($response -ne 'y' -and $response -ne 'Y') {
                    Write-Host "Remove cancelled." -ForegroundColor Yellow
                    return
                }
            }

            if (Test-Path -Path $addinsFolder) {
                # Remove from all *Addins.xml files
                $addinsXmlFiles = Get-ChildItem -Path $addinsFolder -Filter "*Addins.xml" -File -ErrorAction SilentlyContinue
                if (-not $addinsXmlFiles -or $addinsXmlFiles.Count -eq 0) {
                    Write-Warning "No *Addins.xml files found in: $addinsFolder"
                } else {
                    foreach ($file in $addinsXmlFiles) {
                        try {
                            [xml]$xml = Get-Content -Path $file.FullName
                            Write-Host "Removing entry from $($file.Name)..." -ForegroundColor Cyan
                            $removed = Remove-UEAddinStringEntry -XmlDoc $xml -Value $AddinName
                            if ($removed) { $xml.Save($file.FullName); Write-Host "  Removed from $($file.Name)" -ForegroundColor Green }
                            else { Write-Host "  Entry not found in $($file.Name)" -ForegroundColor Yellow }
                        }
                        catch {
                            Write-Warning "Failed processing $($file.Name): $($_.Exception.Message)"
                        }
                    }
                }

                # Remove from all *Customization.xml files
                $customizationXmlFiles = Get-ChildItem -Path $addinsFolder -Filter "*Customization.xml" -File -ErrorAction SilentlyContinue
                if (-not $customizationXmlFiles -or $customizationXmlFiles.Count -eq 0) {
                    Write-Warning "No *Customization.xml files found in: $addinsFolder"
                } else {
                    foreach ($file in $customizationXmlFiles) {
                        try {
                            [xml]$xml = Get-Content -Path $file.FullName
                            Write-Host "Removing entry from $($file.Name)..." -ForegroundColor Cyan
                            $removed = Remove-UECustomizationFileEntry -XmlDoc $xml -Name $AddinName
                            if ($removed) { $xml.Save($file.FullName); Write-Host "  Removed from $($file.Name)" -ForegroundColor Green }
                            else { Write-Host "  Entry not found in $($file.Name)" -ForegroundColor Yellow }
                        }
                        catch {
                            Write-Warning "Failed processing $($file.Name): $($_.Exception.Message)"
                        }
                    }
                }

                # Remove UIC file
                $uicPath = Join-Path -Path $addinsFolder -ChildPath "$AddinName.uic"
                if (Test-Path -Path $uicPath) {
                    Write-Host "Deleting UIC file..." -ForegroundColor Cyan
                    try { Remove-Item -Path $uicPath -Force; Write-Host "  Deleted: $uicPath" -ForegroundColor Green }
                    catch { Write-Warning "Failed to delete UIC file: $uicPath. Error: $($_.Exception.Message)" }
                } else { Write-Host "  UIC file not found: $uicPath" -ForegroundColor Yellow }

                # Remove DLL from addins folder
                $dllPath = Join-Path -Path $addinsFolder -ChildPath "$AddinName.dll"
                if (Test-Path -Path $dllPath) {
                    Write-Host "Deleting DLL file..." -ForegroundColor Cyan
                    try { Remove-Item -Path $dllPath -Force; Write-Host "  Deleted: $dllPath" -ForegroundColor Green }
                    catch { Write-Warning "Failed to delete DLL file: $dllPath. Error: $($_.Exception.Message)" }
                } else { Write-Host "  DLL file not found: $dllPath" -ForegroundColor Yellow }
            }

            $addinSourceDir = Join-Path -Path $CustomizationRootDir -ChildPath "source/$AddinName"
            if (Test-Path -Path $addinSourceDir) {
                Write-Host "Deleting add-in source folder: $addinSourceDir" -ForegroundColor Cyan
                try { Remove-Item -Path $addinSourceDir -Recurse -Force; Write-Host "  Deleted: $addinSourceDir" -ForegroundColor Green }
                catch { Write-Warning "Failed to delete add-in source folder: $addinSourceDir. Error: $($_.Exception.Message)" }
            } else { Write-Host "  Add-in source folder not found: $addinSourceDir" -ForegroundColor Yellow }

            Write-Host "Add-in '$AddinName' removed successfully." -ForegroundColor Green
        }

        Export-ModuleMember -Function Get-VersionParts, Find-RequiredFile, Invoke-UEUnpack, Restore-EnvironmentVariables, Set-EnvironmentConfiguration, Initialize-DirectoryStructure, Install-UEFiles, Invoke-AddinCreation, Invoke-EnvironmentCleanup, Resolve-ExistingEnvironment, Clear-UECustomizationEnvironment, New-UEAddin, Remove-UEAddin, Update-SampleCsprojReferences

    Export-ModuleMember -Function Get-VersionParts, Find-RequiredFile, Invoke-UEUnpack, Restore-EnvironmentVariables, Set-EnvironmentConfiguration, Initialize-DirectoryStructure, Install-UEFiles, Invoke-AddinCreation, Invoke-EnvironmentCleanup, Resolve-ExistingEnvironment, Update-SampleCsprojReferences
