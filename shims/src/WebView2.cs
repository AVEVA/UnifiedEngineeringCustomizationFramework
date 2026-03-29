using System;
using System.ComponentModel;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace Microsoft.Web.WebView2.Core
{
    public class CoreWebView2Settings
    {
        public bool AreDefaultContextMenusEnabled { get; set; }

        public bool IsStatusBarEnabled { get; set; }

        public bool IsZoomControlEnabled { get; set; }

        public bool AreDevToolsEnabled { get; set; }
    }

    public class CoreWebView2NavigationStartingEventArgs : EventArgs
    {
    }

    public class CoreWebView2NavigationCompletedEventArgs : EventArgs
    {
    }

    public class CoreWebView2
    {
        public CoreWebView2Settings Settings { get; } = new CoreWebView2Settings();

        public event EventHandler<CoreWebView2NavigationStartingEventArgs> NavigationStarting;

        public event EventHandler<CoreWebView2NavigationCompletedEventArgs> NavigationCompleted;
    }
}

namespace Microsoft.Web.WebView2.WinForms
{
    public class WebView2 : Control, ISupportInitialize
    {
        public Microsoft.Web.WebView2.Core.CoreWebView2 CoreWebView2 { get; private set; } = new Microsoft.Web.WebView2.Core.CoreWebView2();

        public double ZoomFactor { get; set; }

        public Uri Source { get; set; }

        public Task EnsureCoreWebView2Async(object environment)
        {
            if (CoreWebView2 == null)
            {
                CoreWebView2 = new Microsoft.Web.WebView2.Core.CoreWebView2();
            }

            return Task.CompletedTask;
        }

        public void BeginInit()
        {
        }

        public void EndInit()
        {
        }
    }
}