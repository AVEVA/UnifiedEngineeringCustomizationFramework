using System;
using System.Collections.Generic;

namespace Aveva.ApplicationFramework
{
    public interface IAddinInjected
    {
        string Name { get; }

        string Description { get; }

        void Start(IDependencyResolver resolver);

        void Start(ServiceManager serviceManager);

        void Stop();
    }

    public interface IDependencyResolver
    {
    }

    public sealed class ServiceManager
    {
    }

    public static class DependencyResolver
    {
        private static readonly Aveva.ApplicationFramework.Presentation.WindowManager s_windowManager = new Aveva.ApplicationFramework.Presentation.WindowManager();
        private static readonly Aveva.ApplicationFramework.Presentation.CommandManager s_commandManager = new Aveva.ApplicationFramework.Presentation.CommandManager();
        private static readonly Dictionary<Type, object> s_services = new Dictionary<Type, object>
        {
            { typeof(Aveva.ApplicationFramework.Presentation.IWindowManager), s_windowManager },
            { typeof(Aveva.ApplicationFramework.Presentation.ICommandManager), s_commandManager },
            { typeof(Aveva.ApplicationFramework.Presentation.ICommandBarManager), s_windowManager.CommandBarManager },
        };

        public static T GetImplementationOf<T>() where T : class
        {
            if (s_services.TryGetValue(typeof(T), out object service))
            {
                return service as T;
            }

            return null;
        }
    }

    public static class Log
    {
        private static readonly LoggerProxy s_logger = new LoggerProxy();

        public static LoggerProxy Logger()
        {
            return s_logger;
        }
    }

    public sealed class LoggerProxy
    {
        public void MessageFormat(string format, params object[] args)
        {
        }
    }
}