using System.Windows.Forms;
using Aveva.ApplicationFramework;
using Aveva.Core.Presentation;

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