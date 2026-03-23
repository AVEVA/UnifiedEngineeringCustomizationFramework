# WebpageAddInTemplate

A template for creating Unified Engineering (UE) add-ins that display web pages in a docked window.

## Overview

This template provides a scaffold for building add-ins that embed a web browser control within UE. It includes:

- A docked window with an embedded web browser
- A URL text box for entering custom web addresses
- A "Load" button to navigate to the specified URL
- Pre-configured to display AVEVA's press releases page by default

## Features

- **WebBrowser Control**: Full-featured IE-based web browser embedded in the UE interface
- **Custom URL Navigation**: Users can enter any web address to view
- **Keyboard Support**: Press Enter in the URL box to navigate
- **Auto-protocol**: Automatically adds "https://" if no protocol is specified
- **Loading Indicators**: Visual feedback during page navigation
- **Docked Window**: Integrates seamlessly with the UE window layout system

## Files Included

- `WebpageAddInTemplate.cs` - Main add-in class that creates the docked window
- `WebpageAddInTemplateControl.cs` - User control containing the web browser and URL navigation controls
- `ShowWebpageAddInTemplateCommand.cs` - Command to show/hide the docked window
- `AssemblyInfo.cs` - Assembly metadata
- `WebpageAddInTemplate.csproj` - Visual Studio project file
- `WebpageAddInTemplate.sln` - Visual Studio solution file
- `WebpageAddInTemplate.uic` - UI customization file for toolbar/ribbon integration
- `WebpageAddInTemplateControl.resx` - Resource file for the user control

## Usage

1. Copy this template to create a new add-in project
2. Rename the files and namespaces to match your add-in name
3. Customize the default URL in `WebpageAddInTemplateControl.cs` (line 57)
4. Adjust the window dimensions in `WebpageAddInTemplate.cs` (line 24)
5. Build and deploy the add-in

## Customization Options

### Default URL
Change the default URL by modifying the `txtUrl.Text` property in the `InitializeComponent` method:

```csharp
this.txtUrl.Text = "https://your-url-here.com";
```

### Window Size and Position
Adjust the docked window properties in the `Start` method:

```csharp
_window.Width = 800;  // Change width
_window = windowManager.CreateDockedWindow(AddinKey, "Webpage Viewer", _control, DockedPosition.Right);  // Change position
```

### Browser Settings
Modify browser behavior in `WebpageAddInTemplateControl.cs`:

```csharp
this.webBrowser.ScriptErrorsSuppressed = true;  // Suppress script errors
// Add other WebBrowser properties as needed
```

## Building

1. Ensure the UNIFIED_ENGINEERING_REFERENCE_PATH environment variable is set
2. Open `WebpageAddInTemplate.sln` in Visual Studio
3. Build the solution (F6)
4. The post-build event will copy the DLL and UIC file to the CAF_ADDINS_PATH location

## Notes

- The WebBrowser control uses Internet Explorer rendering engine
- Script errors are suppressed by default to improve user experience
- The template supports both HTTP and HTTPS URLs
- URLs without a protocol prefix will automatically use HTTPS

## Requirements

- .NET Framework 4.8.1
- AVEVA Unified Engineering installation
- Visual Studio 2017 or later (recommended)
