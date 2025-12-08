<#
.SYNOPSIS
    Removes an AVEVA Unified Engineering add-in configuration.

.DESCRIPTION
    This script removes an add-in configuration by:
    - Removing the entry from DesignAddins.xml
    - Removing the CustomizationFile entry from DesignCustomization.xml
    - Deleting the UIC (User Interface Customization) file for the add-in

.PARAMETER CustomizationRootDir
    The root customization directory where the addins folder exists.
    Defaults to the directory containing this script.
    Example: "C:\UECustomisation"

.PARAMETER AddinName
    The name of the add-in to remove.
    Example: "MyCustomAddin"

.PARAMETER Force
    If specified, removes the add-in without prompting for confirmation.

.EXAMPLE
    .\Remove-UEAddin.ps1 -AddinName "MyCustomAddin"

.EXAMPLE
    .\Remove-UEAddin.ps1 -CustomizationRootDir "C:\UECustomisation" -AddinName "MyCustomAddin" -Force
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$CustomizationRootDir = (Split-Path -Path $MyInvocation.MyCommand.Path -Parent | Split-Path -Parent),

    [Parameter(Mandatory = $true)]
    [string]$AddinName,

    [Parameter(Mandatory = $false)]
    [switch]$Force
)

begin {
    $ErrorActionPreference = "Stop"
    # Validate AddinName: only A-Za-z allowed
    if ($AddinName -notmatch '^[A-Za-z]+$') {
        throw "AddinName must only contain letters A-Z or a-z, with no spaces or special characters."
    }
    # Ensure CustomizationRootDir is quoted if it contains spaces
    if ($CustomizationRootDir -match ' ') {
        $CustomizationRootDir = '"' + $CustomizationRootDir + '"'
    }
}

process {
    #region Helper Functions

    function Remove-StringEntry {
        <#
        .SYNOPSIS
            Removes a string entry from an XML document.
        #>
        [CmdletBinding()]
        param (
            [Parameter(Mandatory = $true)]
            [xml]$XmlDoc,

            [Parameter(Mandatory = $true)]
            [string]$Value
        )

        $strings = $XmlDoc.SelectNodes("//string")
        $removed = $false
        foreach ($s in $strings) {
            if ($s.InnerText -eq $Value) {
                $s.ParentNode.RemoveChild($s) | Out-Null
                $removed = $true
                break
            }
        }
        return $removed
    }


    function Remove-CustomizationFile {
        <#
        .SYNOPSIS
            Removes a CustomizationFile entry from the XML document.
        #>
        [CmdletBinding()]
        param (
            [Parameter(Mandatory = $true)]
            [xml]$XmlDoc,

            [Parameter(Mandatory = $true)]
            [string]$Name
        )

        $nodes = $XmlDoc.SelectNodes("//UICustomizationFiles/CustomizationFile")
        $removed = $false
        foreach ($n in $nodes) {
            if ($n.GetAttribute("Name") -eq $Name) {
                $n.ParentNode.RemoveChild($n) | Out-Null
                $removed = $true
                break
            }
        }
        return $removed
    }

    #endregion

    #region Validation

    Write-Host "Removing add-in '$AddinName'..." -ForegroundColor Cyan
    Write-Host "Using customization directory: $CustomizationRootDir" -ForegroundColor Gray

    $addinsFolder = Join-Path -Path $CustomizationRootDir -ChildPath "addins"
    if (-not (Test-Path -Path $addinsFolder)) {
        throw "Addins folder not found at: $addinsFolder"
    }

    #endregion

    #region Confirmation

    if (-not $Force) {
        $response = Read-Host "Are you sure you want to remove add-in '$AddinName'? (y/n)"
        if ($response -ne 'y' -and $response -ne 'Y') {
            Write-Host "Remove cancelled." -ForegroundColor Yellow
            return
        }
    }

    #endregion

    #region Remove from DesignAddins.xml

    $designAddInsXmlPath = Join-Path -Path $addinsFolder -ChildPath "DesignAddins.xml"
    if (-not (Test-Path -Path $designAddInsXmlPath)) {
        Write-Warning "DesignAddins.xml not found at: $designAddInsXmlPath"
    }
    else {
        [xml]$designAddInsXml = Get-Content -Path $designAddInsXmlPath

        Write-Host "Removing entry from DesignAddins.xml..." -ForegroundColor Cyan
        $removed = Remove-StringEntry -XmlDoc $designAddInsXml -Value $AddinName
        if ($removed) {
            $designAddInsXml.Save($designAddInsXmlPath)
            Write-Host "  Removed from DesignAddins.xml" -ForegroundColor Green
        }
        else {
            Write-Host "  Entry not found in DesignAddins.xml" -ForegroundColor Yellow
        }
    }

    #endregion

    #region Remove from DesignCustomization.xml

    $designCustomizationXmlPath = Join-Path -Path $addinsFolder -ChildPath "DesignCustomization.xml"
    if (-not (Test-Path -Path $designCustomizationXmlPath)) {
        Write-Warning "DesignCustomization.xml not found at: $designCustomizationXmlPath"
    }
    else {
        [xml]$designCustomizationXml = Get-Content -Path $designCustomizationXmlPath

        Write-Host "Removing entry from DesignCustomization.xml..." -ForegroundColor Cyan
        $removed = Remove-CustomizationFile -XmlDoc $designCustomizationXml -Name $AddinName
        if ($removed) {
            $designCustomizationXml.Save($designCustomizationXmlPath)
            Write-Host "  Removed from DesignCustomization.xml" -ForegroundColor Green
        }
        else {
            Write-Host "  Entry not found in DesignCustomization.xml" -ForegroundColor Yellow
        }
    }

    #endregion

    #region Delete UIC File

    $uicPath = Join-Path -Path $addinsFolder -ChildPath "$AddinName.uic"
    if (Test-Path -Path $uicPath) {
        Write-Host "Deleting UIC file..." -ForegroundColor Cyan
        try {
            Remove-Item -Path $uicPath -Force
            Write-Host "  Deleted: $uicPath" -ForegroundColor Green
        }
        catch {
            Write-Warning "Failed to delete UIC file: $uicPath. Error: $($_.Exception.Message)"
        }
    }
    else {
        Write-Host "  UIC file not found: $uicPath" -ForegroundColor Yellow
    }

    #endregion

    Write-Host "Add-in '$AddinName' removed successfully." -ForegroundColor Green
    #region Delete Add-in Source Folder
    $addinSourceDir = Join-Path -Path $CustomizationRootDir -ChildPath "source/$AddinName"
    if (Test-Path -Path $addinSourceDir) {
        Write-Host "Deleting add-in source folder: $addinSourceDir" -ForegroundColor Cyan
        try {
            Remove-Item -Path $addinSourceDir -Recurse -Force
            Write-Host "  Deleted: $addinSourceDir" -ForegroundColor Green
        } catch {
            Write-Warning "Failed to delete add-in source folder: $addinSourceDir. Error: $($_.Exception.Message)"
        }
    } else {
        Write-Host "  Add-in source folder not found: $addinSourceDir" -ForegroundColor Yellow
    }
    #endregion
}

end {
}

