using Aveva.ApplicationFramework;
using Aveva.ApplicationFramework.Presentation;
using Aveva.Core.Database;

namespace ConnectWebEndpointAddInTemplate
{
    public class ConnectWebEndpointAddInTemplate : IAddinInjected
    {
        private DockedWindow _window;
        private ConnectWebEndpointAddInTemplateControl _control;
        private ShowConnectWebEndpointAddInTemplateCommand _showCommand;
        private const string AddinKey = "ConnectWebEndpointAddInTemplate.DockedWindow";

        public string Description => "ConnectWebEndpointAddInTemplate scaffold for UE";

        public string Name => "ConnectWebEndpointAddInTemplate";

        public void Start(IDependencyResolver resolver)
        {
            // Resolve window manager and create an empty docked window
            IWindowManager windowManager = DependencyResolver.GetImplementationOf<IWindowManager>();
            _control = new ConnectWebEndpointAddInTemplateControl(resolver);
            _window = windowManager.CreateDockedWindow(AddinKey, "ConnectWebEndpointAddInTemplate", _control, DockedPosition.Right);
            _window.Width = 300;
            _window.SaveLayout = true;

            // Register command to show/hide the docked window
            ICommandManager commandManager = DependencyResolver.GetImplementationOf<ICommandManager>();
            _showCommand = new ShowConnectWebEndpointAddInTemplateCommand(_window);
            commandManager.Commands.Add(_showCommand);
        }

        public void Start(ServiceManager serviceManager)
        {
            // Not used; required by IAddinInjected
        }

        public void Stop()
        {
            // Cleanup hook if needed
        }
    }
}
