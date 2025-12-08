<#
.SYNOPSIS
    Sets up the UE Customization environment structure and configuration.

.DESCRIPTION
    This script creates the necessary directory structure, unpacks UE MSIX files,
    configures environment variables, and sets up customization files for AVEVA
    Unified Engineering add-in development.

.PARAMETER CustomisationRootDir
    The root directory where the customization environment will be created.
    Example: "C:\UECustomisation"

.PARAMETER AddinName
    The name of the custom add-in to configure. Defaults to "MyCustomAddin".

.EXAMPLE
    .\Setup-UECustomizationEnvironment.ps1 -CustomisationRootDir "C:\UECustomisation"

.EXAMPLE
    .\Setup-UECustomizationEnvironment.ps1 -CustomisationRootDir "C:\UECustomisation" -AddinName "MyProject"
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $true)]
    [string]$CustomisationRootDir,

    [Parameter(Mandatory = $false)]
    [string]$AddinName = "MyCustomAddin"
)

begin {
    $ErrorActionPreference = "Stop"
}

process {
    #region Helper Functions

    function Ensure-Directory {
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
        Ensure-Directory (Split-Path -Path $Dest -Parent)
        Copy-Item -Path $Source -Destination $Dest -Force
    }


    function Parse-Version {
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


    function Ensure-StringEntry {
        <#
        .SYNOPSIS
            Ensures a string entry exists in an XML document.
        #>
        [CmdletBinding()]
        param (
            [Parameter(Mandatory = $true)]
            [xml]$XmlDoc,

            [Parameter(Mandatory = $true)]
            [string]$Value
        )

        $strings = $XmlDoc.SelectNodes("//string")
        $exists = $false
        foreach ($s in $strings) {
            if ($s.InnerText -eq $Value) {
                $exists = $true
                break
            }
        }

        if (-not $exists) {
            $newNode = $XmlDoc.CreateElement("string")
            $newNode.InnerText = $Value
            $XmlDoc.DocumentElement.AppendChild($newNode) | Out-Null
        }
    }


    function Ensure-CustomizationFile {
        <#
        .SYNOPSIS
            Ensures a CustomizationFile entry exists in the XML document.
        #>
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
            if ($n.GetAttribute("Name") -eq $Name -and $n.GetAttribute("Path") -eq $Path) {
                return
            }
        }

        # Ensure the container element exists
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

    #endregion

    #region Directory Setup

    Write-Host "Setting up root directory structure..." -ForegroundColor Cyan

    if (Test-Path -Path $CustomisationRootDir) {
        $response = Read-Host "Customisation root directory already exists: $CustomisationRootDir. Do you want to delete it and continue? (y/n)"
        if ($response -eq 'y' -or $response -eq 'Y') {
            Write-Host "Deleting existing directory..." -ForegroundColor Yellow
            Remove-Item -Path $CustomisationRootDir -Recurse -Force
            Write-Host "Directory deleted." -ForegroundColor Green
        }
        else {
            throw "Setup aborted. Root directory already exists: $CustomisationRootDir"
        }
    }
    New-Item -Path $CustomisationRootDir -ItemType Directory | Out-Null

    $sourceFolder = Join-Path -Path $CustomisationRootDir -ChildPath "source"
    $addinsFolder = Join-Path -Path $CustomisationRootDir -ChildPath "addins"
    $binariesFolder = Join-Path -Path $CustomisationRootDir -ChildPath "binaries"

    Write-Host "Creating Source folder at $sourceFolder..." -ForegroundColor Cyan
    Ensure-Directory -Path $sourceFolder

    Write-Host "Creating Addins folder at $addinsFolder..." -ForegroundColor Cyan
    Ensure-Directory -Path $addinsFolder

    Write-Host "Creating Binaries folder at $binariesFolder..." -ForegroundColor Cyan
    Ensure-Directory -Path $binariesFolder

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
            VersionParts  = Parse-Version -Name $_.Name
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

    $binariesDest = Join-Path -Path $CustomisationRootDir -ChildPath "binaries"
    Ensure-Directory -Path $binariesDest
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

    Write-Host "Copying samples to $sourceFolder..." -ForegroundColor Cyan
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::ExtractToDirectory($samplesZip, $sourceFolder, $true)

    # Copy DesignAddins.xml and DesignCustomization.xml from MSIX unpack
    Copy-FileSafe -Source $designAddinsXml -Dest (Join-Path -Path $addinsFolder -ChildPath "DesignAddins.xml")
    Copy-FileSafe -Source $designCustomizationXml -Dest (Join-Path -Path $addinsFolder -ChildPath "DesignCustomization.xml")

    #endregion

    #region Addin Configuration

    # Ensure DesignAddins.xml contains addin reference
    $designAddInsXmlPath = Join-Path -Path $addinsFolder -ChildPath "DesignAddins.xml"
    [xml]$designAddInsXml = Get-Content -Path $designAddInsXmlPath

    Write-Host "Updating DesignAddins.xml entries..." -ForegroundColor Cyan
    Ensure-StringEntry -XmlDoc $designAddInsXml -Value $AddinName
    $designAddInsXml.Save($designAddInsXmlPath)

    # Ensure DesignCustomization.xml contains CustomizationFile
    $designCustomizationXmlPath = Join-Path -Path $addinsFolder -ChildPath "DesignCustomization.xml"
    [xml]$designCustomizationXml = Get-Content -Path $designCustomizationXmlPath

    $uicPath = Join-Path -Path $addinsFolder -ChildPath "$AddinName.uic"
    Ensure-CustomizationFile -XmlDoc $designCustomizationXml -Name $AddinName -Path $uicPath
    $designCustomizationXml.Save($designCustomizationXmlPath)

    #endregion

    #region UIC File Creation

    Write-Host "Creating UIC file $uicPath..." -ForegroundColor Cyan
    $uicContent = @"
<?xml version="1.0" encoding="utf-8"?>
<UserInterfaceCustomization
  xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
  xmlns:xsd="http://www.w3.org/2001/XMLSchema"
  xmlns="www.aveva.com">
  <Version>1.0</Version>
  <FormsMetaData />
  <Tools/>
  <InstanceTools />
  <MenuBar />
  <CommandBars />
  <TaskPanes />
  <ContextMenus />
  <AreaLeftTools />
  <AreaRightTools />
  <FooterTools />
  <NavigationMenuTools />
  <QATTools />
  <ContextualTabGroups />
  <TabToolbarTools />
  <Tabs/>
  <MiniToolbarTools />
  <Namespace>$AddinName</Namespace>
</UserInterfaceCustomization>
"@
    Set-Content -Path $uicPath -Value $uicContent -Encoding UTF8

    #endregion

    Write-Host "Finished." -ForegroundColor Green
}

end {
}
