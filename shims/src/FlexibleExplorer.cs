using System.IO;
using System.Windows.Forms;
using Aveva.ApplicationFramework;
using Aveva.Core.Presentation;

namespace Aveva.Core.FlexibleExplorer
{
    public enum RefreshOperation
    {
        None,
        NodesOnly,
        NodesWithCollections,
        WholeTree,
    }

    public class RefreshArguments
    {
        public DbChangesEventArgs DbChangesEventArgs { get; set; }

        public object DbRawChanges { get; set; }

        public RefreshOperation RefreshType { get; set; }
    }

    public interface IFlexibleExplorerRefreshManager
    {
        RefreshArguments GetRefreshType(RefreshArguments refreshArguments);
    }

    public class XmlDefinitionProvider
    {
        public XmlDefinitionProvider(string xmlContent, string fileName)
        {
        }

        public object RootDefinitions { get; } = new object[0];

        public static string GetLocalFile(string path)
        {
            return File.Exists(path) ? path : null;
        }
    }
}

namespace Aveva.Core.FlexibleExplorer
{
    public class FlexibleExplorer : Control
    {
        public FlexibleExplorer(IDependencyResolver dependencyResolver, object viewContext, bool useDefaultImages)
        {
        }

        public BorderStyle BorderStyle { get; set; }

        public bool DisplayCheckBox { get; set; }

        public bool DisplayLockIndicator { get; set; }

        public bool DisplayClaimIndicator { get; set; }

        public bool DisplayReadOnlyIndicator { get; set; }

        public Aveva.Core.FlexibleExplorer.IFlexibleExplorerRefreshManager CustomRefreshManager { get; set; }

        public void MultiSelect(bool enabled)
        {
        }

        public void CreateRoots(object rootDefinitions, bool preserveExisting)
        {
        }
    }
}