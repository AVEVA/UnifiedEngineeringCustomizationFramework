using Aveva.ApplicationFramework;
using Aveva.ApplicationFramework.Presentation;
using Aveva.Core.Database;

namespace TemplateAddIn
{
    public class TemplateAddIn : IAddinInjected
    {
        private DockedWindow _window;
        private TemplateAddInControl _control;
        private ShowTemplateAddInCommand _showCommand;
        private const string AddinKey = "TemplateAddIn.DockedWindow";

        public string Description => "Template add-in scaffold for UE";

        public string Name => "TemplateAddIn";

        public void Start(IDependencyResolver resolver)
        {
            // Resolve window manager and create an empty docked window
            IWindowManager windowManager = DependencyResolver.GetImplementationOf<IWindowManager>();
            _control = new TemplateAddInControl();
            _window = windowManager.CreateDockedWindow(AddinKey, "Template Add-In", _control, DockedPosition.Right);
            _window.Width = 300;
            _window.SaveLayout = true;

            // Register command to show/hide the docked window
            ICommandManager commandManager = DependencyResolver.GetImplementationOf<ICommandManager>();
            _showCommand = new ShowTemplateAddInCommand(_window);
            commandManager.Commands.Add(_showCommand);
        }

        public void Start(ServiceManager serviceManager)
        {
            // Not used in this template; required by IAddinInjected
        }

        public void Stop()
        {
            // Cleanup hook if needed
        }
    }
}
