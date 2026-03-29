using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Windows.Forms;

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

namespace Aveva.ApplicationFramework.Presentation
{
    public class Command
    {
        public string Key { get; set; }

        public IList<string> List { get; } = new List<string>();

        public object Value { get; set; }

        public bool Checked { get; set; }

        public virtual void Execute()
        {
        }
    }

    public enum DockedPosition
    {
        Left,
        Right,
        Top,
        Bottom,
    }

    public class DockedWindow
    {
        public event CancelEventHandler Closing;

        public event EventHandler Closed;

        public string Key { get; set; }

        public string Title { get; set; }

        public Control Content { get; set; }

        public DockedPosition Position { get; set; }

        public int Width { get; set; }

        public bool SaveLayout { get; set; }

        public bool Visible { get; private set; }

        public void Show()
        {
            Visible = true;
        }

        public void Hide()
        {
            Visible = false;
        }

        public void Close()
        {
            CancelEventArgs args = new CancelEventArgs();
            Closing?.Invoke(this, args);
            if (args.Cancel)
            {
                return;
            }

            Visible = false;
            Closed?.Invoke(this, EventArgs.Empty);
        }
    }

    public interface IWindowManager
    {
        event EventHandler WindowLayoutLoaded;

        ICommandBarManager CommandBarManager { get; }

        DockedWindow CreateDockedWindow(string key, string title, Control control, DockedPosition position);
    }

    public interface ICommandManager
    {
        CommandCollection Commands { get; }
    }

    public interface ICommandBarManager
    {
        event EventHandler UILoaded;

        ToolCollection RootTools { get; }
    }

    public interface ITool
    {
        string Key { get; set; }

        bool Checked { get; set; }

        event EventHandler ToolClick;
    }

    public sealed class CommandCollection : List<Command>
    {
    }

    public class CommandManager : ICommandManager
    {
        public CommandCollection Commands { get; } = new CommandCollection();
    }

    public class WindowManager : IWindowManager
    {
        public event EventHandler WindowLayoutLoaded;

        public ICommandBarManager CommandBarManager { get; } = new CommandBarManager();

        public DockedWindow CreateDockedWindow(string key, string title, Control control, DockedPosition position)
        {
            WindowLayoutLoaded?.Invoke(this, EventArgs.Empty);
            return new DockedWindow
            {
                Key = key,
                Title = title,
                Content = control,
                Position = position,
            };
        }
    }

    public class CommandBarManager : ICommandBarManager
    {
        public event EventHandler UILoaded;

        public ToolCollection RootTools { get; } = new ToolCollection();

        public void RaiseUiLoaded()
        {
            UILoaded?.Invoke(this, EventArgs.Empty);
        }
    }

    public class ToolEventArgs : EventArgs
    {
        public string Key { get; set; }
    }

    public delegate void ToolEventHandler(object sender, ToolEventArgs args);

    public class ToolBase : ITool
    {
        public string Key { get; set; }

        public bool Checked { get; set; }

        public event EventHandler ToolClick;

        protected void RaiseToolClick()
        {
            ToolClick?.Invoke(this, EventArgs.Empty);
        }
    }

    public class ButtonTool : ToolBase
    {
    }

    public class StateButtonTool : ToolBase
    {
    }

    public class MenuTool : ToolBase
    {
        public bool IsContextMenu { get; set; }

        public ToolCollection Tools { get; } = new ToolCollection();
    }

    public class ToolCollection
    {
        private readonly Dictionary<string, ITool> _items = new Dictionary<string, ITool>(StringComparer.OrdinalIgnoreCase);

        public event ToolEventHandler ToolAdded;

        public ITool this[string key] => _items.TryGetValue(key, out ITool tool) ? tool : null;

        public bool Contains(string key)
        {
            return _items.ContainsKey(key);
        }

        public MenuTool AddMenuTool(string key, string caption, object image, string category)
        {
            MenuTool tool = new MenuTool { Key = key };
            _items[key] = tool;
            ToolAdded?.Invoke(this, new ToolEventArgs { Key = key });
            return tool;
        }

        public ButtonTool AddButtonTool(string key, string caption, object image, string category)
        {
            ButtonTool tool = new ButtonTool { Key = key };
            _items[key] = tool;
            ToolAdded?.Invoke(this, new ToolEventArgs { Key = key });
            return tool;
        }

        public ITool AddTool(string key)
        {
            if (_items.TryGetValue(key, out ITool existing))
            {
                return existing;
            }

            ButtonTool tool = new ButtonTool { Key = key };
            _items[key] = tool;
            ToolAdded?.Invoke(this, new ToolEventArgs { Key = key });
            return tool;
        }
    }

    public static class MessageBoxEx
    {
        public static DialogResult Show(string text)
        {
            return DialogResult.OK;
        }

        public static DialogResult Show(string text, string caption, MessageBoxButtons buttons, MessageBoxIcon icon)
        {
            return DialogResult.OK;
        }
    }
}