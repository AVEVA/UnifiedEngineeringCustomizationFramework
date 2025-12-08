# .NET Customization

**Author:** Stuart Smith  
**Updated:** June 20, 2024

## Flexible Explorer Add-In Setup

### 1. Download and Install the UE MSIX

### 2. Unpack

Run this command from a command line:

```powershell
UE -tool:unpack
```

This will extract to a location like:
```
C:\Users\Public\Documents\AVEVA\Unpack\AVEVA.UnifiedEngineering\3000.2404
```

### 3. Locate Necessary Files

In this folder, you will find a file named `samples.zip` along with all the required binaries and XML files.

### 4. Copy and Extract Samples

Extract the contents of `samples.zip` into your own source code folder, e.g., `C:\source\SampleAddins`.

### 5. Open Flexible Explorer Solution

1. Launch Visual Studio
2. Open the Flexible Explorer Solution

### 6. Set Reference Path

Add the extracted MSIX folder (e.g., `C:\Users\Public\Documents\AVEVA\Unpack\AVEVA.UnifiedEngineering\3000.2404`) to the Reference Path in Visual Studio for the FlexibleExplorerAddin sample project:

1. Right-click on the project
2. Select **Properties → Reference Paths**
3. Add the path

### 7. Build the Sample

Build the sample project (FlexibleExplorerAddin).

### 8. Create Addins Folder

Create a new folder named `Addins` at a desired location, e.g., `D:\MyPlace\Addins`.

### 9. Copy Files

Copy the following files to the Addins folder (e.g., `D:\MyPlace\Addins`):
- `FlexibleExplorerAddin.dll` (from `C:\source\SampleAddins\FlexibleExplorerAddin\bin\Release`)
- `FlexibleExplorerSample.xml` (from `C:\source\SampleAddins\FlexibleExplorerAddin`)

### 10. Edit DesignAddins.xml

1. Copy `DesignAddins.xml` from the extracted MSIX folder to `D:\MyPlace\Addins`
2. Edit `DesignAddins.xml` and add the following line at the bottom of the file:

```xml
<string>FlexibleExplorerAddin</string>
```

### 11. Copy DesignCustomization.xml

Copy `DesignCustomization.xml` from the extracted MSIX folder to `D:\MyPlace\Addins`.

### 12. Add Reference to UIC File

Edit `DesignAddins.xml` and add a reference to your UIC file:

```xml
<CustomizationFile Name="MyExample" Path="D:\MyPlace\Addins\MyExample.uic"/>
```

### 13. Create MyExample.uic File

Create a file named `MyExample.uic` in `D:\MyPlace\Addins` with the following contents:

```xml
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
	<Namespace>MyExample</Namespace>
</UserInterfaceCustomization>
```

### 14. Set Custom Environment Variables

Set the following variables in the `custom_evars.bat` file located in the project root folder:

```batch
SET CAF_ADDINS_PATH=D:\MyPlace\Addins\
SET CAF_UIC_PATH=D:\MyPlace\Addins\
```

### 15. Verify Environment Variables

Start E3D Design and verify from the command window that the environment variables are correctly set:

```
q evar 'CAF_ADDINS_PATH'
q evar 'CAF_UIC_PATH'
```

### 16. Use UI Customization

Use the UI customization capabilities in E3D (accessible via the wrench icon in the top right corner):

1. Select the `MyExample.uic` file to be active
2. Create a new tab named `MyOwnTab`
3. Create a state button named `MyOwnStateButton` and add the command `Aveva.ShowFlexibleExplorerCommand`
4. Add a group below the `MyOwnTab`
5. Drag and drop `MyOwnStateButton` to the group below `MyOwnTab`
6. Apply and confirm your changes