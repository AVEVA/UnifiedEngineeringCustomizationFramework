using System.IO;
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