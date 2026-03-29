//Copyright 1974 to current year. AVEVA Solutions Limited and its subsidiaries. All rights reserved in original code only.
using System;
using System.IO;
using System.Reflection;
using System.Text;
using System.Windows.Forms;
using System.Xml;
using Aveva.ApplicationFramework;
using Aveva.Core.FlexibleExplorer;

namespace Aveva.Core.Samples
{
    public partial class MyFlexibleExplorerControl : UserControl
    {
        /// <summary>
        /// The flexible explorer.
        /// </summary>
        private global::Aveva.Core.FlexibleExplorer.FlexibleExplorer _flexibleExplorer;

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
        /// Loads XML content securely with XXE protection.
        /// </summary>
        /// <param name="xmlFilePath">The path to the XML file.</param>
        /// <returns>The XML content as a string.</returns>
        private string LoadXmlSecurely(string xmlFilePath)
        {
            // Create secure XML reader settings (XXE Protection)
            var xmlReaderSettings = new XmlReaderSettings
            {
                DtdProcessing = DtdProcessing.Prohibit,  // Disable DTD processing
                XmlResolver = null,  // Disable external entity resolution
                MaxCharactersFromEntities = 1024,  // Limit entity expansion
                MaxCharactersInDocument = 10485760  // 10MB limit
            };

            var xmlDoc = new XmlDocument();

            // Load XML using secure settings
            using (var xmlReader = XmlReader.Create(xmlFilePath, xmlReaderSettings))
            {
                xmlDoc.Load(xmlReader);
            }

            // Return the safely loaded XML content
            return xmlDoc.OuterXml;
        }

        /// <summary>
        /// Initialises the Flexible Explorer.
        /// </summary>
        /// <param name="rootNode">The root node.</param>
        /// <returns>
        /// A FlexibleExplorer.
        /// </returns>
        private global::Aveva.Core.FlexibleExplorer.FlexibleExplorer InitialiseFlexibleExplorer(string xmlFileName)
        {
            if (_flexibleExplorer != null)
            {
                
            }
            else
            {
                _flexibleExplorer = new global::Aveva.Core.FlexibleExplorer.FlexibleExplorer(_dependencyResolver, null, true);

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

                    // Load XML securely with XXE protection
                    string xmlContent = LoadXmlSecurely(xmlFile);
                    
                    var definitionProvider = new XmlDefinitionProvider(xmlContent, xmlFileName);

                    _flexibleExplorer.CreateRoots(definitionProvider.RootDefinitions, false);
                }
                catch (XmlException ex)
                {
                    // Handle XML parsing errors
                    Log.Logger().MessageFormat("XML parsing error in {0}: {1}", xmlFileName, ex.Message);
                    ApplicationFramework.Presentation.MessageBoxEx.Show(
                        $"Failed to load XML configuration: {ex.Message}",
                        "Configuration Error",
                        MessageBoxButtons.OK,
                        MessageBoxIcon.Error);
                }
                catch (Utilities.Messaging.PdmsException ex)
                {
                    ApplicationFramework.Presentation.MessageBoxEx.Show(ex.Error.MessageText());
                }
                catch (Exception ex)
                {
                    Log.Logger().MessageFormat("Error initializing Flexible Explorer: {0}", ex.Message);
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
