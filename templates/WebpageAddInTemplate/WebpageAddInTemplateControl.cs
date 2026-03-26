using System;
using System.Threading.Tasks;
using System.Windows.Forms;
using Aveva.ApplicationFramework;
using Microsoft.Web.WebView2.WinForms;
using Microsoft.Web.WebView2.Core;

namespace WebpageAddInTemplate
{
    public class WebpageAddInTemplateControl : UserControl
    {
        private Button btnLoad;
        private TextBox txtUrl;
        private WebView2 webView;
        private Label lblUrl;
        private bool _isInitialized = false;

        /// <summary>
        /// The dependency resolver.
        /// </summary>
        private readonly IDependencyResolver _dependencyResolver;

        /// <summary>
        /// Constructor.
        /// </summary>
        /// <param name="dependencyResolver">The dependency resolver.</param>
        public WebpageAddInTemplateControl(IDependencyResolver dependencyResolver)
        {
            _dependencyResolver = dependencyResolver;

            InitializeComponent();
            InitializeWebView();
        }

        private async void InitializeWebView()
        {
            try
            {
                await webView.EnsureCoreWebView2Async(null);
                _isInitialized = true;
                
                // Load the default URL after initialization
                LoadUrl(txtUrl.Text);
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Error initializing WebView2: {ex.Message}\n\nPlease ensure Microsoft Edge WebView2 Runtime is installed.", 
                    "Initialization Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void InitializeComponent()
        {
            this.lblUrl = new System.Windows.Forms.Label();
            this.txtUrl = new System.Windows.Forms.TextBox();
            this.btnLoad = new System.Windows.Forms.Button();
            this.webView = new Microsoft.Web.WebView2.WinForms.WebView2();
            ((System.ComponentModel.ISupportInitialize)(this.webView)).BeginInit();
            this.SuspendLayout();
            // 
            // lblUrl
            // 
            this.lblUrl.AutoSize = true;
            this.lblUrl.Location = new System.Drawing.Point(12, 15);
            this.lblUrl.Name = "lblUrl";
            this.lblUrl.Size = new System.Drawing.Size(32, 13);
            this.lblUrl.TabIndex = 0;
            this.lblUrl.Text = "URL:";
            // 
            // txtUrl
            // 
            this.txtUrl.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.txtUrl.Location = new System.Drawing.Point(50, 12);
            this.txtUrl.Name = "txtUrl";
            this.txtUrl.Size = new System.Drawing.Size(570, 20);
            this.txtUrl.TabIndex = 1;
            this.txtUrl.Text = "https://www.aveva.com/en/about/news/press-releases/";
            this.txtUrl.KeyPress += new System.Windows.Forms.KeyPressEventHandler(this.txtUrl_KeyPress);
            // 
            // btnLoad
            // 
            this.btnLoad.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.btnLoad.Location = new System.Drawing.Point(626, 10);
            this.btnLoad.Name = "btnLoad";
            this.btnLoad.Size = new System.Drawing.Size(75, 23);
            this.btnLoad.TabIndex = 2;
            this.btnLoad.Text = "Load";
            this.btnLoad.UseVisualStyleBackColor = true;
            this.btnLoad.Click += new System.EventHandler(this.btnLoad_Click);
            // 
            // webView
            // 
            this.webView.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.webView.Location = new System.Drawing.Point(12, 40);
            this.webView.Name = "webView";
            this.webView.Size = new System.Drawing.Size(689, 600);
            this.webView.TabIndex = 3;
            this.webView.ZoomFactor = 1D;
            // 
            // WebpageAddInTemplateControl
            // 
            this.Controls.Add(this.webView);
            this.Controls.Add(this.btnLoad);
            this.Controls.Add(this.txtUrl);
            this.Controls.Add(this.lblUrl);
            this.Name = "WebpageAddInTemplateControl";
            this.Size = new System.Drawing.Size(713, 652);
            ((System.ComponentModel.ISupportInitialize)(this.webView)).EndInit();
            this.ResumeLayout(false);
            this.PerformLayout();
        }

        private void btnLoad_Click(object sender, EventArgs e)
        {
            LoadUrl(txtUrl.Text);
        }

        private void txtUrl_KeyPress(object sender, KeyPressEventArgs e)
        {
            // Load URL when Enter key is pressed
            if (e.KeyChar == (char)Keys.Enter)
            {
                LoadUrl(txtUrl.Text);
                e.Handled = true; // Prevent the beep sound
            }
        }

        private void LoadUrl(string url)
        {
            try
            {
                if (!_isInitialized)
                {
                    MessageBox.Show("WebView2 is still initializing. Please wait a moment and try again.", 
                        "Not Ready", MessageBoxButtons.OK, MessageBoxIcon.Information);
                    return;
                }

                if (string.IsNullOrWhiteSpace(url))
                {
                    MessageBox.Show("Please enter a valid URL.", "Invalid URL", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    return;
                }

                // Ensure the URL has a protocol
                if (!url.StartsWith("http://", StringComparison.OrdinalIgnoreCase) && 
                    !url.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
                {
                    url = "https://" + url;
                    txtUrl.Text = url;
                }

                btnLoad.Enabled = false;
                btnLoad.Text = "Loading...";

                webView.Source = new Uri(url);
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Error navigating to URL: {ex.Message}", "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                btnLoad.Text = "Load";
                btnLoad.Enabled = true;
            }
        }

        protected override void OnLoad(EventArgs e)
        {
            base.OnLoad(e);
            
            // Subscribe to WebView2 events
            if (webView.CoreWebView2 != null)
            {
                webView.CoreWebView2.NavigationCompleted += CoreWebView2_NavigationCompleted;
                webView.CoreWebView2.NavigationStarting += CoreWebView2_NavigationStarting;
            }
        }

        private void CoreWebView2_NavigationStarting(object sender, CoreWebView2NavigationStartingEventArgs e)
        {
            if (InvokeRequired)
            {
                Invoke(new Action(() =>
                {
                    btnLoad.Enabled = false;
                    btnLoad.Text = "Loading...";
                }));
            }
            else
            {
                btnLoad.Enabled = false;
                btnLoad.Text = "Loading...";
            }
        }

        private void CoreWebView2_NavigationCompleted(object sender, CoreWebView2NavigationCompletedEventArgs e)
        {
            if (InvokeRequired)
            {
                Invoke(new Action(() =>
                {
                    btnLoad.Enabled = true;
                    btnLoad.Text = "Load";
                }));
            }
            else
            {
                btnLoad.Enabled = true;
                btnLoad.Text = "Load";
            }
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
                if (webView != null && webView.CoreWebView2 != null)
                {
                    webView.CoreWebView2.NavigationCompleted -= CoreWebView2_NavigationCompleted;
                    webView.CoreWebView2.NavigationStarting -= CoreWebView2_NavigationStarting;
                }
                webView?.Dispose();
            }
            base.Dispose(disposing);
        }
    }
}
