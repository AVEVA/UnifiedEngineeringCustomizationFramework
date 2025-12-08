param(
  [Parameter(Mandatory=$true)]
  [string]$CustomisationRootDir,          # e.g. "C:\UECustomisation"
  [Parameter(Mandatory=$false)]
  [string]$AddinName = "MyCustomAddin"
)

$ErrorActionPreference = "Stop"

function Ensure-Directory {
  param([string]$Path)
  if (-not (Test-Path -Path $Path)) {
    New-Item -Path $Path -ItemType Directory | Out-Null
  }
}

function Copy-FileSafe {
  param([string]$Source, [string]$Dest)
  if (-not (Test-Path -Path $Source)) {
    throw "Missing source file: $Source"
  }
  Ensure-Directory (Split-Path -Path $Dest -Parent)
  Copy-Item -Path $Source -Destination $Dest -Force
}

Write-Host "Setting up root directory structure..." -ForegroundColor Cyan
if (Test-Path -Path $CustomisationRootDir) {
$response = Read-Host "Customisation root directory already exists: $CustomisationRootDir. Do you want to delete it and continue? (y/n)"
if ($response -eq 'y' -or $response -eq 'Y') {
    Write-Host "Deleting existing directory..." -ForegroundColor Yellow
    Remove-Item -Path $CustomisationRootDir -Recurse -Force
    Write-Host "Directory deleted." -ForegroundColor Green
} else {
    throw "Setup aborted. Root directory already exists: $CustomisationRootDir"
}
}
New-Item -Path $CustomisationRootDir -ItemType Directory | Out-Null

$SourceFolder = Join-Path $CustomisationRootDir "source"
$AddinsFolder = Join-Path $CustomisationRootDir "addins"
$BinariesFolder = Join-Path $CustomisationRootDir "binaries"
Write-Host "Creating Source folder at $SourceFolder ..." -ForegroundColor Cyan
Ensure-Directory $SourceFolder
Write-Host "Creating Addins folder at $AddinsFolder ..." -ForegroundColor Cyan
Ensure-Directory $AddinsFolder
Write-Host "Creating Binaries folder at $BinariesFolder ..." -ForegroundColor Cyan
Ensure-Directory $BinariesFolder

# Set environment variables (User-level)
Write-Host "Setting user environment variables CAF_ADDINS_PATH and CAF_UIC_PATH ..." -ForegroundColor Cyan
[Environment]::SetEnvironmentVariable("CAF_ADDINS_PATH", $AddinsFolder + "\")
[Environment]::SetEnvironmentVariable("CAF_UIC_PATH", $AddinsFolder + "\")
Write-Host "Environment variables set for current user." -ForegroundColor Green

# Run UE unpack tool and copy latest binaries
Write-Host "Running 'UE -tool:unpack' to extract MSIX..." -ForegroundColor Cyan
try {
  $unpackCmd = "UE -tool:unpack"
  Write-Host "Executing: $unpackCmd" -ForegroundColor DarkGray
  & UE -tool:unpack | Out-Null
} catch {
  throw "Failed to run UE unpack tool. Ensure 'UE' is in PATH and accessible. Error: $($_.Exception.Message)"
}

$unpackBase = "C:\Users\Public\Documents\AVEVA\Unpack\AVEVA.UnifiedEngineering"
if (-not (Test-Path -Path $unpackBase)) {
  throw "Expected unpack base folder not found: $unpackBase"
}

Write-Host "Locating latest unpacked version under $unpackBase ..." -ForegroundColor Cyan
$dirs = Get-ChildItem -Path $unpackBase -Directory -ErrorAction SilentlyContinue
if (-not $dirs -or $dirs.Count -eq 0) {
  throw "No versioned directories found under $unpackBase"
}

# Sort by version using semantic-like comparison on folder name, fallback to LastWriteTime
function Parse-Version {
  param([string]$name)
  try {
    # Expect formats like 3000.2404 or similar; split non-digit separators
    $parts = $name -split "[^0-9]+" | Where-Object { $_ -ne "" }
    return (@($parts | ForEach-Object {[int]$_}))
  } catch { return @() }
}

$dirsWithVersion = $dirs | ForEach-Object {
  [PSCustomObject]@{
    Name = $_.Name
    Path = $_.FullName
    VersionParts = Parse-Version -name $_.Name
    LastWriteTime = $_.LastWriteTime
  }
}

if ($dirsWithVersion | Where-Object { $_.VersionParts.Count -gt 0 }) {
  $latest = $dirsWithVersion | Sort-Object -Property @{Expression={ $_.VersionParts[0] }; Descending=$true}, @{Expression={ $_.VersionParts[1] }; Descending=$true}, @{Expression={ $_.VersionParts[2] }; Descending=$true} -ErrorAction SilentlyContinue | Select-Object -First 1
} else {
  $latest = $dirsWithVersion | Sort-Object -Property LastWriteTime -Descending | Select-Object -First 1
}

if (-not $latest) { throw "Unable to determine latest unpacked version folder." }
Write-Host "Latest unpacked folder: $($latest.Path)" -ForegroundColor Green

$binariesDest = Join-Path $CustomisationRootDir "binaries"
Ensure-Directory $binariesDest
Write-Host "Copying binaries to $binariesDest ..." -ForegroundColor Cyan
Copy-Item -Path (Join-Path $latest.Path "*") -Destination $binariesDest -Recurse -Force

$samplesZip = Join-Path $binariesDest "samples.zip"
$designAddinsXml = Join-Path $binariesDest "DesignAddins.xml"
$designCustomizationXml = Join-Path $binariesDest "DesignCustomization.xml"

foreach ($f in @($samplesZip, $designAddinsXml, $designCustomizationXml)) {
  if (-not (Test-Path -Path $f)) { throw "Required file missing under MSIX unpack root: $f" }
}

Write-Host "Copying samples to $SourceFolder ..." -ForegroundColor Cyan
Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::ExtractToDirectory($samplesZip, $SourceFolder, $true)

# Copy DesignAddins.xml and DesignCustomization.xml from MSIX unpack
Copy-FileSafe -Source $designAddinsXml -Dest (Join-Path $AddinsFolder "DesignAddins.xml")
Copy-FileSafe -Source $designCustomizationXml -Dest (Join-Path $AddinsFolder "DesignCustomization.xml")

# # if AddinName has not been provided, skip the rest
# if ([string]::IsNullOrWhiteSpace($AddinName)) {
#     Write-Host "No AddinName provided. Skipping addin configuration." -ForegroundColor Yellow
#     Write-Host "Finished." -ForegroundColor Green
#     return
# }

# Ensure DesignAddins.xml contains addin reference
$designAddInsXmlPath = Join-Path $AddinsFolder "DesignAddins.xml"
[xml]$designAddInsXml = Get-Content -Path $designAddInsXmlPath

function Ensure-StringEntry {
  param([xml]$XmlDoc, [string]$Value)
  $strings = $XmlDoc.SelectNodes("//string")
  $exists = $false
  foreach ($s in $strings) { if ($s.InnerText -eq $Value) { $exists = $true; break } }
  if (-not $exists) {
    $newNode = $XmlDoc.CreateElement("string")
    $newNode.InnerText = $Value
    $XmlDoc.DocumentElement.AppendChild($newNode) | Out-Null
  }
}

Write-Host "Updating DesignAddins.xml entries..." -ForegroundColor Cyan
Ensure-StringEntry -XmlDoc $designAddInsXml -Value $AddinName
$designAddInsXml.Save($designAddInsXmlPath)

# Ensure DesignCustomization.xml contains CustomizationFile
$designCustomizationXmlPath = Join-Path $AddinsFolder "DesignCustomization.xml"
[xml]$designCustomizationXml = Get-Content -Path $designCustomizationXmlPath

function Ensure-CustomizationFile {
  param([xml]$XmlDoc, [string]$Name, [string]$Path)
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

$uicPath = Join-Path $AddinsFolder ("$AddinName.uic")
Ensure-CustomizationFile -XmlDoc $designCustomizationXml -Name $AddinName -Path $uicPath
$designCustomizationXml.Save($designCustomizationXmlPath)

# Create UIC file
Write-Host "Creating UIC file $uicPath ..." -ForegroundColor Cyan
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

Write-Host "Finished." -ForegroundColor Green
