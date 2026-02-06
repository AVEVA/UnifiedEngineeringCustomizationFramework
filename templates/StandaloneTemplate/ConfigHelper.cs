using System;
using System.Collections.Generic;
using System.Configuration;
using System.IO;
using System.Linq;
using System.ServiceModel.Configuration;
using System.Xml.Linq;

namespace StandaloneTemplate
{
    /// <summary>
    /// Helper class for reading configuration from app.config file.
    /// </summary>
    public class ConfigHelper
    {
        private readonly string _assemblyFolder;

        /// <summary>
        /// Initializes a new instance of the ConfigHelper class.
        /// </summary>
        /// <param name="assemblyFolder">The folder containing the assembly and config files</param>
        public ConfigHelper(string assemblyFolder)
        {
            _assemblyFolder = assemblyFolder;
        }

        /// <summary>
        /// Reads configuration values from a specified section of the config file.
        /// </summary>
        /// <param name="configFile">The config file name</param>
        /// <param name="sectionName">The section name to read</param>
        /// <returns>Dictionary of configuration key-value pairs</returns>
        public Dictionary<string, string> ReadConfigurations(string configFile, string sectionName)
        {
            var configFileName = Path.Combine(_assemblyFolder, configFile);
            if (string.IsNullOrEmpty(configFileName))
            {
                return null;
            }

            var configSection = GetSpecificConfigSection(configFileName, sectionName);
            if (configSection?.Root == null)
            {
                return new Dictionary<string, string>();
            }

            var dict = configSection.Root.Elements("add")
                .ToDictionary(
                    e => e.Attribute("key")?.Value ?? string.Empty,
                    e => e.Attribute("value")?.Value ?? string.Empty);

            return dict;
        }

        /// <summary>
        /// Gets a specific configuration section from the config file.
        /// </summary>
        private XDocument GetSpecificConfigSection(string configFileName, string sectionName)
        {
            if (string.IsNullOrEmpty(configFileName) || string.IsNullOrEmpty(sectionName))
            {
                throw new ArgumentNullException();
            }

            return XDocument.Parse(GetRawConfigFileSection(configFileName, sectionName));
        }

        /// <summary>
        /// Gets the raw XML content of a configuration section.
        /// </summary>
        private string GetRawConfigFileSection(string configFilePath, string sectionName)
        {
            var map = new ExeConfigurationFileMap
            {
                ExeConfigFilename = configFilePath
            };

            var config = ConfigurationManager.OpenMappedExeConfiguration(map, ConfigurationUserLevel.None);
            _ = ServiceModelSectionGroup.GetSectionGroup(config);

            var defaultSection = (DefaultSection)config.Sections[sectionName];
            return defaultSection.SectionInformation.GetRawXml();
        }
    }
}
