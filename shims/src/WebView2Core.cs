using System;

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