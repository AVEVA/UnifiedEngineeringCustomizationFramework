@{
    Projects = @{
        'Aveva.ApplicationFramework' = @{
            Sources = @(
                'src\ApplicationFramework.cs'
            )
            ProjectReferences = @(
                'Aveva.ApplicationFramework.Presentation'
            )
        }
        'Aveva.ApplicationFramework.Implementation' = @{}
        'Aveva.ApplicationFramework.Presentation' = @{
            Sources = @(
                'src\ApplicationFrameworkPresentation.cs'
            )
        }
        'Aveva.Core.Database' = @{
            Sources = @(
                'src\Database.cs'
            )
            ProjectReferences = @(
                'Aveva.Core.Geometry'
                'Aveva.Core.Utilities'
            )
        }
        'Aveva.Core.Database.Filters' = @{
            Sources = @(
                'src\Filters.cs'
            )
            ProjectReferences = @(
                'Aveva.Core.Database'
            )
        }
        'Aveva.Core.FlexibleExplorer.Control' = @{
            Sources = @(
                'src\FlexibleExplorer.cs'
            )
            ProjectReferences = @(
                'Aveva.ApplicationFramework'
                'Aveva.Core.FlexibleExplorer.Core'
                'Aveva.Core.Presentation'
            )
        }
        'Aveva.Core.FlexibleExplorer.Core' = @{
            Sources = @(
                'src\FlexibleExplorerCore.cs'
            )
            ProjectReferences = @(
                'Aveva.Core.Presentation'
            )
        }
        'Aveva.Core.Geometry' = @{
            Sources = @(
                'src\Geometry.cs'
            )
        }
        'Aveva.Core.Implementation' = @{}
        'Aveva.Core.Presentation' = @{
            Sources = @(
                'src\Presentation.cs'
            )
            ProjectReferences = @(
                'Aveva.ApplicationFramework.Presentation'
                'Aveva.Core.Database'
                'PMLNet'
            )
        }
        'Aveva.Core.Utilities' = @{
            Sources = @(
                'src\Utilities.cs'
            )
        }
        'Aveva.Core3D.Clasher' = @{
            Sources = @(
                'src\Clasher.cs'
            )
            ProjectReferences = @(
                'Aveva.Core.Database'
                'Aveva.Core.Geometry'
            )
        }
        'GridControl' = @{}
        'Microsoft.Web.WebView2.Core' = @{
            Sources = @(
                'src\WebView2Core.cs'
            )
        }
        'Microsoft.Web.WebView2.WinForms' = @{
            Sources = @(
                'src\WebView2.cs'
            )
            ProjectReferences = @(
                'Microsoft.Web.WebView2.Core'
            )
        }
        'Newtonsoft.Json' = @{
            Sources = @(
                'src\Json.cs'
            )
        }
        'PMLNet' = @{
            Sources = @(
                'src\PmlNet.cs'
            )
            RootNamespace = 'Aveva.Core.PMLNet'
        }
        'StartUp' = @{}
    }
}