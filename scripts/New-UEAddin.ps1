<#
.SYNOPSIS
    Creates a new AVEVA Unified Engineering add-in configuration.

.DESCRIPTION
    This script creates a new add-in configuration by:
    - Adding an entry to DesignAddins.xml
    - Adding a CustomizationFile entry to DesignCustomization.xml
    - Creating a UIC (User Interface Customization) file for the add-in

    This script is typically called by Setup-UECustomizationEnvironment.ps1, but can
    also be used independently to add additional add-ins to an existing environment.

.PARAMETER CustomizationRootDir
    The root customization directory where the addins folder exists.
    Defaults to the directory containing this script.
    Example: "C:\UECustomisation"

.PARAMETER AddinName
    The name of the add-in to create. This will be used for file names and
    configuration entries.
    Example: "MyCustomAddin"

.EXAMPLE
    .\New-UEAddin.ps1 -AddinName "MyCustomAddin"

.EXAMPLE
    .\New-UEAddin.ps1 -CustomizationRootDir "C:\UECustomisation" -AddinName "SecondAddin"
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$CustomizationRootDir = (Split-Path -Path $MyInvocation.MyCommand.Path -Parent | Split-Path -Parent),

    [Parameter(Mandatory = $true)]
    [string]$AddinName
)

begin {
    $ErrorActionPreference = "Stop"
}

process {
    #region Helper Functions

    function Add-StringEntry {
        <#
        .SYNOPSIS
            Adds a string entry to an XML document if it doesn't already exist.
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


    function Add-CustomizationFile {
        <#
        .SYNOPSIS
            Adds a CustomizationFile entry to the XML document if it doesn't already exist.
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

    #region Validation

    Write-Host "Using customization directory: $CustomizationRootDir" -ForegroundColor Gray
    $addinsFolder = Join-Path -Path $CustomizationRootDir -ChildPath "addins"
    if (-not (Test-Path -Path $addinsFolder)) {
        throw "Addins folder not found at: $addinsFolder. Ensure Setup-UECustomizationEnvironment.ps1 has been run first."
    }

    #endregion

    #region Add-in Configuration

    # Ensure DesignAddins.xml contains addin reference
    $designAddInsXmlPath = Join-Path -Path $addinsFolder -ChildPath "DesignAddins.xml"
    if (-not (Test-Path -Path $designAddInsXmlPath)) {
        throw "DesignAddins.xml not found at: $designAddInsXmlPath"
    }

    [xml]$designAddInsXml = Get-Content -Path $designAddInsXmlPath

    Write-Host "Updating DesignAddins.xml entries for add-in '$AddinName'..." -ForegroundColor Cyan
    Add-StringEntry -XmlDoc $designAddInsXml -Value $AddinName
    $designAddInsXml.Save($designAddInsXmlPath)
    Write-Host "DesignAddins.xml updated." -ForegroundColor Green

    # Ensure DesignCustomization.xml contains CustomizationFile
    $designCustomizationXmlPath = Join-Path -Path $addinsFolder -ChildPath "DesignCustomization.xml"
    if (-not (Test-Path -Path $designCustomizationXmlPath)) {
        throw "DesignCustomization.xml not found at: $designCustomizationXmlPath"
    }

    [xml]$designCustomizationXml = Get-Content -Path $designCustomizationXmlPath

    $uicPath = Join-Path -Path $addinsFolder -ChildPath "$AddinName.uic"
    Write-Host "Updating DesignCustomization.xml entries for add-in '$AddinName'..." -ForegroundColor Cyan
    Add-CustomizationFile -XmlDoc $designCustomizationXml -Name $AddinName -Path $uicPath
    $designCustomizationXml.Save($designCustomizationXmlPath)
    Write-Host "DesignCustomization.xml updated." -ForegroundColor Green

    #endregion

    #region UIC File Creation

    Write-Host "Creating UIC file for add-in '$AddinName'..." -ForegroundColor Cyan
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
    Write-Host "UIC file created at: $uicPath" -ForegroundColor Green

    #endregion

    Write-Host "Add-in '$AddinName' created successfully." -ForegroundColor Green
}

end {
}

