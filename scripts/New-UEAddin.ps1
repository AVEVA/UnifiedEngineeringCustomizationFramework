<#
.SYNOPSIS
    Creates a new AVEVA Unified Engineering add-in configuration.

.DESCRIPTION
    This script creates a new add-in configuration by:
    - Adding an entry to DesignAddins.xml
    begin {
        $ErrorActionPreference = "Stop"
        $modulePath = Join-Path -Path $PSScriptRoot -ChildPath "UECustomizationFunctions.psm1"
        Import-Module -Name $modulePath -Force -ErrorAction Stop
    }

    process {
        New-UEAddin -AddinName $AddinName
    }
  <TaskPanes />
  <ContextMenus />
  <AreaLeftTools />
  <AreaRightTools />
  <FooterTools />
  <NavigationMenuTools />
  <QATTools />
  <ContextualTabGroups />
  <TabToolbarTools />
  <Tabs>
    <Tab Name="${AddinName}.Tab0">
      <Caption>${AddinName}</Caption>
      <ContextualTabGroup>
        <Item>None</Item>
      </ContextualTabGroup>
      <Groups>
        <Group Name="${AddinName}.${AddinName}Group1">
          <Tools>
            <Tool Name="${AddinName}.StateButton1" />
          </Tools>
          <Caption>${AddinName}</Caption>
        </Group>
      </Groups>
    </Tab>
  </Tabs>
  <MiniToolbarTools />
  <Namespace>${AddinName}</Namespace>
</UserInterfaceCustomization>
"@
    Set-Content -Path $uicPath -Value $uicContent -Encoding UTF8
    Write-Host "UIC file created at: $uicPath" -ForegroundColor Green

    #endregion

    Write-Host "Add-in '$AddinName' created successfully." -ForegroundColor Green
    #region TemplateAddIn Copy and Rename
    $sourceTemplateDir = Join-Path -Path $CustomizationRootDir -ChildPath "source/TemplateAddIn"
    $targetAddinDir = Join-Path -Path $CustomizationRootDir -ChildPath "source/$AddinName"
    if (-not (Test-Path -Path $sourceTemplateDir)) {
        throw "TemplateAddIn folder not found at: $sourceTemplateDir"
    }
    Write-Host "Copying TemplateAddIn to $targetAddinDir (excluding .vs/bin/obj/logs and temp files)..." -ForegroundColor Cyan
    # Use robocopy to avoid locked files and exclude ignored content
    $excludeDirs = @('bin', 'obj', '.vs', 'logs', 'log')
    $excludeFiles = @('*.user', '*.suo', '*.rsuser', '*.userprefs', '*.pdb', '*.ipdb', '*.iobj', '*.obj', '*.pch', '*.log', '*.tlog', '*.tmp', '*.cache', '*.ilk')
    $xdArgs = $excludeDirs | ForEach-Object { '/XD', $_ }
    $xfArgs = $excludeFiles | ForEach-Object { '/XF', $_ }
    $robocopyArgs = @($sourceTemplateDir, $targetAddinDir, '/E', '/NFL', '/NDL', '/NJH', '/NJS', '/NC', '/NS', '/R:2', '/W:1') + $xdArgs + $xfArgs
    $robocopyResult = & robocopy @robocopyArgs
    $rc = $LASTEXITCODE
    if ($rc -ge 8) {
        throw "Robocopy failed with exit code $rc while copying template. Output: $robocopyResult"
    }

    # Rename files and folders containing 'TemplateAddIn' in their names
    $itemsToRename = Get-ChildItem -Path $targetAddinDir -Recurse -Force | Where-Object { $_.Name -like '*TemplateAddIn*' }
    foreach ($item in $itemsToRename) {
        $newName = $item.Name -replace 'TemplateAddIn', $AddinName
        Rename-Item -Path $item.FullName -NewName $newName
    }

    # Replace all occurrences of 'TemplateAddIn' in all files
    $filesToEdit = Get-ChildItem -Path $targetAddinDir -Recurse -File -Force
    foreach ($file in $filesToEdit) {
        (Get-Content $file.FullName -Raw) -replace 'TemplateAddIn', $AddinName | Set-Content $file.FullName -Encoding UTF8
    }
    Write-Host "TemplateAddIn copy and rename complete." -ForegroundColor Green
    #endregion
}

end {
}

