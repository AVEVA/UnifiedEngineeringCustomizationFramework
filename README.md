# UE Customization Environment Setup

This repository provides PowerShell scripts to set up and manage a customization environment for AVEVA Unified Engineering (UE) add-in development.

## Overview

The scripts automate the process of:
- Creating a structured directory environment for UE customization
- Unpacking the UE MSIX installation package
- Configuring environment variables
- Managing add-in configurations
- Cleaning up the customization environment

## Repository Structure

```
.
├── scripts/                    # PowerShell scripts directory
│   ├── Setup-UECustomizationEnvironment.ps1
│   ├── New-UEAddin.ps1
│   ├── Remove-UEAddin.ps1
│   └── Clear-UECustomizationEnvironment.ps1
├── README.md
└── Instructions.md
```

## Customization Environment Structure

Once set up, the customization environment will have the following structure:

```
CustomizationRootDir/
├── samples/              # Extracted samples from MSIX
├── addins/              # Add-in configuration and UIC files
│   ├── DesignAddins.xml
│   ├── DesignCustomization.xml
│   └── [AddinName].uic  # User Interface Customization files
└── binaries/            # Copied binaries from MSIX unpack
```

## Scripts

### 1. Setup-UECustomizationEnvironment.ps1

**Purpose:** Creates the initial customization environment and optionally creates the first add-in.

**Parameters:**
- `CustomizationRootDir` (optional): Root directory for the customization environment. Defaults to the script's directory.
- `AddinName` (optional): Name of an add-in to create during setup. If not specified, only the base environment is created.

**Usage:**

```powershell
# Setup with default directory
.\scripts\Setup-UECustomizationEnvironment.ps1

# Setup and create an add-in
.\scripts\Setup-UECustomizationEnvironment.ps1 -AddinName "MyCustomAddin"

# Setup with custom directory
.\scripts\Setup-UECustomizationEnvironment.ps1 -CustomizationRootDir "C:\MyCustomization" -AddinName "MyAddin"
```

**What it does:**
1. Creates directory structure (source, addins, binaries)
2. Sets environment variables `CAF_ADDINS_PATH` and `CAF_UIC_PATH`
3. Runs `UE -tool:unpack` to extract the MSIX
4. Copies binaries and samples to appropriate folders
5. Copies configuration files (DesignAddins.xml, DesignCustomization.xml)
6. Optionally calls `New-UEAddin.ps1` if `AddinName` is provided
7. Cleans up existing folders if they exist (prompts user)

**Requirements:**
- PowerShell 5.0 or higher
- `UE` command available in PATH
- Access to `C:\Users\Public\Documents\AVEVA\Unpack\AVEVA.UnifiedEngineering`

---

### 2. New-UEAddin.ps1

**Purpose:** Creates a new add-in configuration within an existing customization environment.

**Parameters:**
- `CustomizationRootDir` (optional): Root customization directory. Defaults to the script's directory.
- `AddinName` (required): Name of the add-in to create.

**Usage:**

```powershell
# Create an add-in in the default directory
.\scripts\New-UEAddin.ps1 -AddinName "MySecondAddin"

# Create an add-in in a specific directory
.\scripts\New-UEAddin.ps1 -CustomizationRootDir "C:\MyCustomization" -AddinName "MyAddin"
```

**What it does:**
1. Validates the customization environment exists
2. Adds the add-in name to `DesignAddins.xml`
3. Adds a CustomizationFile entry to `DesignCustomization.xml`
4. Creates a new `.uic` (User Interface Customization) file for the add-in

---

### 3. Remove-UEAddin.ps1

**Purpose:** Removes an existing add-in configuration from the customization environment.

**Parameters:**
- `CustomizationRootDir` (optional): Root customization directory. Defaults to the script's directory.
- `AddinName` (required): Name of the add-in to remove.
- `Force` (optional): Removes the add-in without prompting for confirmation.

**Usage:**

```powershell
# Remove an add-in with confirmation
.\scripts\Remove-UEAddin.ps1 -AddinName "MyCustomAddin"

# Remove an add-in without confirmation
.\scripts\Remove-UEAddin.ps1 -AddinName "MyCustomAddin" -Force

# Remove from a specific directory
.\scripts\Remove-UEAddin.ps1 -CustomizationRootDir "C:\MyCustomization" -AddinName "MyAddin" -Force
```

**What it does:**
1. Validates the customization environment exists
2. Removes the add-in entry from `DesignAddins.xml`
3. Removes the CustomizationFile entry from `DesignCustomization.xml`
4. Deletes the `.uic` file for the add-in
5. Prompts for confirmation unless `-Force` is used

---

### 4. Clear-UECustomizationEnvironment.ps1

**Purpose:** Cleans up the customization environment by removing all generated folders.

**Parameters:**
- `CustomizationRootDir` (optional): Root customization directory. Defaults to the script's directory.
- `Force` (optional): Deletes folders without prompting for confirmation.

**Usage:**

```powershell
# Clear with confirmation
.\scripts\Clear-UECustomizationEnvironment.ps1

# Clear without confirmation
.\scripts\Clear-UECustomizationEnvironment.ps1 -Force

# Clear a specific directory
.\scripts\Clear-UECustomizationEnvironment.ps1 -CustomizationRootDir "C:\MyCustomization" -Force
```

**What it does:**
1. Lists folders to be deleted (source, addins, binaries)
2. Prompts for confirmation (unless `-Force` is used)
3. Removes all three folders
4. Preserves the root customization directory

---

## Environment Variables

The setup script sets the following environment variables at the User level:

- **CAF_ADDINS_PATH**: Points to the addins folder (e.g., `C:\UECustomisation\addins\`)
- **CAF_UIC_PATH**: Points to the addins folder (e.g., `C:\UECustomisation\addins\`)

These variables are set for both the current process and persist for future sessions.

## Quick Start Guide

### First-time Setup

```powershell
# 1. Navigate to the repository directory
cd C:\Git\UECustomisation

# 2. Run setup to create the environment
.\scripts\Setup-UECustomizationEnvironment.ps1 -AddinName "MyFirstAddin"
```

### Add Additional Add-ins

```powershell
# Create more add-ins as needed
.\scripts\New-UEAddin.ps1 -AddinName "MySecondAddin"
.\scripts\New-UEAddin.ps1 -AddinName "MyThirdAddin"
```

### Remove an Add-in

```powershell
# Remove a specific add-in
.\scripts\Remove-UEAddin.ps1 -AddinName "MySecondAddin" -Force
```

### Clean and Re-setup

```powershell
# Clean up the environment
.\scripts\Clear-UECustomizationEnvironment.ps1 -Force

# Run setup again
.\scripts\Setup-UECustomizationEnvironment.ps1 -AddinName "MyAddin"
```

## Troubleshooting

### "UE command not found"
- Ensure the AVEVA Unified Engineering application is installed
- Add the UE installation directory to your PATH environment variable
- Run the setup script from a PowerShell session that has UE in its PATH

### "Expected unpack base folder not found"
- Run `UE -tool:unpack` manually first to create the unpack directory
- Default unpack location: `C:\Users\Public\Documents\AVEVA\Unpack\AVEVA.UnifiedEngineering`

### "Addins folder not found"
- Ensure `Setup-UECustomizationEnvironment.ps1` has been run successfully
- Check that the customization root directory path is correct

### Permission Denied
- Run PowerShell as Administrator if you encounter permission issues
- Ensure you have write access to the customization directory

## Notes

- All scripts use `[CmdletBinding()]` for advanced function features
- Scripts follow PowerShell best practices from the [PowerShell Practice and Style Guide](https://github.com/PoshCode/PowerShellPracticeAndStyle)
- All function names use approved PowerShell verbs
- Scripts include comprehensive error handling and user feedback
- Changes to XML files are automatically saved

## License

[Add your license information here]

## Author

[Add author information here]

