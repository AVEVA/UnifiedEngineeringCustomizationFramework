using Aveva.ApplicationFramework;
using Aveva.ApplicationFramework.Presentation;
using Aveva.Core.Database;

namespace ConnectWebEndpointAddinTemplate
{
    public class ConnectWebEndpointAddinTemplate : IAddinInjected
    {
        private DockedWindow _window;
        private ConnectWebEndpointAddinTemplateControl _control;
        private ShowConnectWebEndpointAddinTemplateCommand _showCommand;
        private const string AddinKey = "ConnectWebEndpointAddinTemplate.DockedWindow";

        public string Description => "ConnectWebEndpointAddinTemplate scaffold for UE";

        public string Name => "ConnectWebEndpointAddinTemplate";

        public void Start(IDependencyResolver resolver)
        {
            // Resolve window manager and create an empty docked window
            IWindowManager windowManager = DependencyResolver.GetImplementationOf<IWindowManager>();
            _control = new ConnectWebEndpointAddinTemplateControl(resolver);
            _window = windowManager.CreateDockedWindow(AddinKey, "ConnectWebEndpointAddinTemplate", _control, DockedPosition.Right);
            _window.Width = 300;
            _window.SaveLayout = true;

            // Register command to show/hide the docked window
            ICommandManager commandManager = DependencyResolver.GetImplementationOf<ICommandManager>();
            _showCommand = new ShowConnectWebEndpointAddinTemplateCommand(_window);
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
