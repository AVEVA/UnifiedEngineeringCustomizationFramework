//Copyright 1974 to current year. AVEVA Solutions Limited and its subsidiaries. All rights reserved in original code only.
using System;
using System.IO;
using System.Reflection;
using System.Windows.Forms;
using Aveva.ApplicationFramework;
using Aveva.Core.FlexibleExplorer;

namespace Aveva.Core.Samples
{
    public partial class MyFlexibleExplorerControl : UserControl
    {
        /// <summary>
        /// The flexible explorer.
        /// </summary>
        private FlexibleExplorer.FlexibleExplorer _flexibleExplorer;

        /// <summary>
        /// The dependency resolver.
        /// </summary>
        private readonly IDependencyResolver _dependencyResolver;

        /// <summary>
        ///  A panel to host the control   
        /// </summary>
        private Panel panel1;

        /// <summary>
        /// The example XML file.
        /// </summary>
        public static string ExampleXml = "FlexibleExplorerAddInTemplate.xml";

        /// <summary>
        /// Constructor.
        /// </summary>
        /// <param name="dependencyResolver">The dependency resolver.</param>
        public MyFlexibleExplorerControl(IDependencyResolver dependencyResolver)
        {
            _flexibleExplorer = null;
            _dependencyResolver = dependencyResolver;

            InitializeComponent();
        }

        /// <summary>
        /// Adds the Flexible Explorer to the panel.
        /// </summary>
        internal void AddFlexibleExplorer()
        {
            panel1.Controls.Add(InitialiseFlexibleExplorer(ExampleXml));
        }

        /// <summary>
        /// Initialises the Flexible Explorer.
        /// </summary>
        /// <param name="rootNode">The root node.</param>
        /// <returns>
        /// A FlexibleExplorer.
        /// </returns>
        private FlexibleExplorer.FlexibleExplorer InitialiseFlexibleExplorer(string xmlFileName)
        {
            if (_flexibleExplorer != null)
            {
                
            }
            else
            {
                _flexibleExplorer = new FlexibleExplorer.FlexibleExplorer(_dependencyResolver, null, true);

                _flexibleExplorer.Dock = DockStyle.Fill;
                _flexibleExplorer.BorderStyle = BorderStyle.FixedSingle;

                _flexibleExplorer.DisplayCheckBox = false;
                _flexibleExplorer.DisplayLockIndicator = false;
                _flexibleExplorer.DisplayClaimIndicator = false;
                _flexibleExplorer.DisplayReadOnlyIndicator = false;

                // Set custom refresh manager
                _flexibleExplorer.CustomRefreshManager = new MyCustomRefreshManager();

                _flexibleExplorer.MultiSelect(true);

                try
                {
                    // locate the config file alongside to this assembly
                    var xmlFile = XmlDefinitionProvider.GetLocalFile(Path.Combine(
                        Path.GetDirectoryName(Assembly.GetExecutingAssembly().Location),
                        xmlFileName));

                    if (xmlFile == null)
                    {
                        Log.Logger().MessageFormat("XML file not found: {0}", xmlFileName);
                        return null;
                    }
                    var definitionProvider = new XmlDefinitionProvider((new StreamReader(xmlFile)).ReadToEnd(), xmlFileName);

                    _flexibleExplorer.CreateRoots(definitionProvider.RootDefinitions, false);
                }
                catch (Utilities.Messaging.PdmsException ex)
                {
                    ApplicationFramework.Presentation.MessageBoxEx.Show(ex.Error.MessageText());
                }
                catch (Exception ex)
                {
                    ApplicationFramework.Presentation.MessageBoxEx.Show(ex.Message);
                }
            }
            
            return _flexibleExplorer;
        }

        private void InitializeComponent()
        {
            this.panel1 = new Panel();
            this.SuspendLayout();
            // 
            // panel1
            // 
            this.panel1.Dock = DockStyle.Fill;
            this.panel1.Location = new System.Drawing.Point(0, 0);
            this.panel1.Name = "panel1";
            this.panel1.Size = new System.Drawing.Size(364, 471);
            this.panel1.TabIndex = 0;
            // 
            // MyFlexibleExplorerControl
            // 
            this.Controls.Add(this.panel1);
            this.Name = "MyFlexibleExplorerControl";
            this.Size = new System.Drawing.Size(364, 471);
            this.ResumeLayout(false);
        }
        
    }
}
