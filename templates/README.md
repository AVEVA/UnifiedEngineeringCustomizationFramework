# UE Customization Templates

This directory contains template projects for creating AVEVA Unified Engineering (UE) add-ins. Each template provides a starting point for a specific type of customization or add-in functionality.

## Available Templates

### DockedFormAddInTemplate

**Purpose:** Base template for creating a docked form AVEVA Unified Engineering add-in with UI customization.

**Description:**  
The DockedFormAddInTemplate is a fully functional add-in template that demonstrates best practices for developing custom add-ins with docked windows. It includes:

- **DockedFormAddInTemplate.cs** - Main add-in class implementing the add-in interface
- **ShowDockedFormAddInTemplateCommand.cs** - Command handler for the add-in button
- **DockedFormAddInTemplateControl.cs** - Windows Forms UserControl for the add-in UI
- **DockedFormAddInTemplateControl.resx** - UI resource file for the control
- **DockedFormAddInTemplate.uic** - User Interface Customization file defining the ribbon and toolbar items
- **DockedFormAddInTemplate.csproj** - C# project file with proper build configuration
- **DockedFormAddInTemplate.sln** - Visual Studio solution file

**Use When:**  
You want to create a standard add-in with a docked window, custom user interface, command handlers, and ribbon/toolbar integration.

**How to Use:**  
Use the `New-UEAddin.ps1` script with your desired add-in name. The script will:
1. Copy this entire template folder to `source/[YourAddinName]/`
2. Rename all files and folders containing "DockedFormAddInTemplate" to your add-in name
3. Replace all text occurrences of "DockedFormAddInTemplate" with your add-in name throughout the project

```powershell
.\scripts\New-UEAddin.ps1 -AddinName "MyCustomAddin" -Template "DockedFormAddInTemplate"
```

### AttributeBrowserAddInTemplate

**Purpose:** Template for creating an attribute browser add-in that displays and manages element attributes in a docked window.

**Description:**  
The AttributeBrowserAddInTemplate provides a complete implementation for browsing element attributes in AVEVA Unified Engineering. It includes:

- **AttributeBrowserAddInTemplate.cs** - Main add-in class with current element tracking
- **ShowAttributeBrowserAddInTemplateCommand.cs** - Command handler for showing/hiding the attribute browser
- **AttributeListControl.cs** - Custom control for displaying attribute lists
- **AttributeListControl.Designer.cs** - Designer-generated code for the control
- **AttributeListControl.resx** - UI resource file for the attribute list control
- **AttributeBrowserAddInTemplate.uic** - User Interface Customization file defining the ribbon button
- **AttributeBrowserAddInTemplate.csproj** - C# project file with proper build configuration
- **AttributeBrowserAddInTemplate.sln** - Visual Studio solution file

**Use When:**  
You need to create an add-in that displays element attributes, responds to current element changes, or provides attribute browsing capabilities.

**How to Use:**  
Use the `New-UEAddin.ps1` script with your desired add-in name. The script will:
1. Copy this entire template folder to `source/[YourAddinName]/`
2. Rename all files and folders containing "AttributeBrowserAddInTemplate" to your add-in name
3. Replace all text occurrences of "AttributeBrowserAddInTemplate" with your add-in name throughout the project

```powershell
.\scripts\New-UEAddin.ps1 -AddinName "MyAttributeBrowser" -Template "AttributeBrowserAddInTemplate"
```

### FlexibleExplorerAddInTemplate

**Purpose:** Template for creating a flexible explorer add-in that provides customizable tree-based navigation and exploration of project elements.

**Description:**  
The FlexibleExplorerAddInTemplate provides a complete implementation for building custom explorer views in AVEVA Unified Engineering. It includes:

- **FlexibleExplorerAddInTemplate.cs** - Main add-in class implementing the add-in interface
- **ShowFlexibleExplorerAddInTemplateCommand.cs** - Command handler for showing/hiding the explorer window
- **MyFlexibleExplorerControl.cs** - Custom control implementing the flexible explorer UI
- **MyFlexibleExplorerControl.resx** - UI resource file for the explorer control
- **MyCustomRefreshManager.cs** - Custom refresh manager for handling explorer data updates
- **FlexibleExplorerAddInTemplate.uic** - User Interface Customization file defining the ribbon button
- **FlexibleExplorerAddInTemplate.xml** - Configuration file for explorer settings
- **FlexibleExplorerAddInTemplate.resources** - Additional resource file for the template
- **FlexibleExplorerAddInTemplate.csproj** - C# project file with proper build configuration
- **FlexibleExplorerAddInTemplate.sln** - Visual Studio solution file

**Use When:**  
You need to create a custom explorer or navigation view that allows users to browse project elements in a tree structure with custom filtering, sorting, or display options.

**How to Use:**  
Use the `New-UEAddin.ps1` script with your desired add-in name. The script will:
1. Copy this entire template folder to `source/[YourAddinName]/`
2. Rename all files and folders containing "FlexibleExplorerAddInTemplate" to your add-in name
3. Replace all text occurrences of "FlexibleExplorerAddInTemplate" with your add-in name throughout the project

```powershell
.\scripts\New-UEAddin.ps1 -AddinName "MyProjectExplorer" -Template "FlexibleExplorerAddInTemplate"
```

### NetGridAddInTemplate

**Purpose:** Template for creating a grid-based add-in that displays data in a tabular format using the NetGrid control.

**Description:**  
The NetGridAddInTemplate provides a complete implementation for displaying data in a grid/table format in AVEVA Unified Engineering. It includes:

- **NetGridAddInTemplate.cs** - Main add-in class implementing the add-in interface
- **ShowNetGridAddInTemplateCommand.cs** - Command handler for showing/hiding the grid window
- **NetGridAddInTemplateControl.cs** - Custom control implementing the NetGrid UI
- **NetGridAddInTemplateControl.resx** - UI resource file for the grid control
- **NetGridAddInTemplate.uic** - User Interface Customization file defining the ribbon button
- **NetGridAddInTemplate.csproj** - C# project file with proper build configuration
- **NetGridAddInTemplate.sln** - Visual Studio solution file

**Use When:**  
You need to create an add-in that displays data in a tabular grid format, such as equipment lists, attribute tables, reports, or any data that benefits from row/column presentation with sorting and filtering capabilities.

**How to Use:**  
Use the `New-UEAddin.ps1` script with your desired add-in name. The script will:
1. Copy this entire template folder to `source/[YourAddinName]/`
2. Rename all files and folders containing "NetGridAddInTemplate" to your add-in name
3. Replace all text occurrences of "NetGridAddInTemplate" with your add-in name throughout the project

```powershell
.\scripts\New-UEAddin.ps1 -AddinName "MyDataGrid" -Template "NetGridAddInTemplate"
```

## Adding New Templates

To add a new template to this directory:

1. **Create a new folder** in `templates/` following the naming convention: `[Functionality]AddInTemplate` (e.g., `ReportExtensionAddInTemplate`, `DataHandlerAddInTemplate`)
2. **Implement the template** with all necessary source files for your specific use case
3. **Document the template** by adding a new section to this README with:
   - Purpose
   - Description of included files
   - Use cases
   - How to use it with the scripting framework
4. **Update the New-UEAddin script** if needed to support multiple template types

## Template Naming Convention

For consistency, template folder names should follow the pattern:
- **Format**: `[FunctionalityName]AddInTemplate`
- Use PascalCase for the functionality name
- Always end with `AddInTemplate`

Examples:
- `ReportExtensionAddInTemplate` - For add-ins that extend reporting functionality
- `DataHandlerAddInTemplate` - For add-ins that handle data processing
- `PropertyEditorAddInTemplate` - For add-ins that edit object properties
- `CustomToolAddInTemplate` - For add-ins that add custom tools

**Note:** The existing `TemplateAddIn` folder follows the original naming convention and serves as the base template. New templates should follow the `[Functionality]AddInTemplate` naming pattern.

## Best Practices

When creating a new template:
- Include a `.sln` (Solution) and `.csproj` (Project) file for Visual Studio compatibility
- Include all necessary `.uic` (User Interface Customization) files
- Provide placeholder implementations with comments explaining key extension points
- Use naming conventions consistent with the TemplateAddIn
- Exclude build artifacts (bin/, obj/, .vs/ folders) before committing
- Include XML documentation comments for public classes and methods
