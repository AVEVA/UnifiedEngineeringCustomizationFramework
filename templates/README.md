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

### WebEndpointAddInTemplate

**Purpose:** Template for creating web/API endpoint integration add-ins with JSON data handling and visualization in a docked window.

**Description:**  
The WebEndpointAddInTemplate provides a foundation for building add-ins that integrate with web services, REST APIs, or handle JSON data. It includes:

- **WebEndpointAddInTemplate.cs** - Main add-in class implementing the add-in interface
- **ShowWebEndpointAddInTemplateCommand.cs** - Command handler for showing/hiding the docked window
- **WebEndpointAddInTemplateControl.cs** - Windows Forms UserControl with DataGridView for JSON visualization
- **WebEndpointAddInTemplateControl.resx** - UI resource file for the control
- **WebEndpointAddInTemplate.uic** - User Interface Customization file defining the ribbon tab and button
- **WebEndpointAddInTemplate.csproj** - C# project file configured with Newtonsoft.Json reference
- **WebEndpointAddInTemplate.sln** - Visual Studio solution file

**Features:**
- Pre-configured JSON parsing and handling using Newtonsoft.Json
- DataGridView control for displaying hierarchical JSON data
- Example implementation of JSON generation and visualization
- Button-based interaction pattern for triggering data operations

**Use When:**  
You need to create an add-in that:
- Communicates with external web services or REST APIs
- Processes and displays JSON data
- Integrates external data sources into AVEVA Unified Engineering
- Requires structured data visualization in a grid format

**How to Use:**  
Use the `New-UEAddin.ps1` script with your desired add-in name. The script will:
1. Copy this entire template folder to `source/[YourAddinName]/`
2. Rename all files and folders containing "WebEndpointAddInTemplate" to your add-in name
3. Replace all text occurrences of "WebEndpointAddInTemplate" with your add-in name throughout the project

```powershell
.\scripts\New-UEAddin.ps1 -AddinName "MyApiConnector" -Template "WebEndpointAddInTemplate"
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
