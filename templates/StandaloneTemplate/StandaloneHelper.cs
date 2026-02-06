using System;
using System.Collections.Generic;
using System.IO;
using System.Reflection;

using Aveva.E3D.Standalone;

namespace StandaloneTemplate
{
    /// <summary>
    /// Helper class for setting up and managing the standalone E3D environment.
    /// </summary>
    public class StandaloneHelper
    {
        private readonly string _assemblyFolder;
        private Dictionary<string, string> _environmentVariables;
        private Dictionary<string, string> _e3dLaunchConfig;

        /// <summary>
        /// Initializes a new instance of the StandaloneHelper class.
        /// </summary>
        public StandaloneHelper()
        {
            _assemblyFolder = Path.GetDirectoryName(Assembly.GetExecutingAssembly().Location);
        }

        /// <summary>
        /// Sets up the environment variables required for standalone E3D operation.
        /// </summary>
        /// <returns>Dictionary containing E3D launch configuration</returns>
        public Dictionary<string, string> SetEnvironment()
        {
            var configHelper = new ConfigHelper(_assemblyFolder);

            // Read environment variables from config
            _environmentVariables = configHelper.ReadConfigurations("app.config", "EnvironmentVariables");

            // Set environment variables
            foreach (var kvp in _environmentVariables)
            {
                var value = kvp.Value;
                
                // Append to PATH if it's the PATH variable
                if (kvp.Key.Equals("PATH", StringComparison.OrdinalIgnoreCase))
                {
                    value = kvp.Value + ";" + Environment.GetEnvironmentVariable("PATH");
                }
                
                Environment.SetEnvironmentVariable(kvp.Key, value);
            }

            // Read E3D launch configuration
            _e3dLaunchConfig = configHelper.ReadConfigurations("app.config", "E3DLaunch");

            return _e3dLaunchConfig;
        }

        /// <summary>
        /// Starts the standalone E3D session.
        /// </summary>
        public void Start()
        {
            if (_e3dLaunchConfig == null)
            {
                throw new InvalidOperationException("SetEnvironment must be called before Start");
            }

            // Initialize the standalone session with module configuration
            Standalone.Start(int.Parse(_e3dLaunchConfig["MODULE_NUMBER"]));
        }

        /// <summary>
        /// Stops the standalone E3D session.
        /// </summary>
        public void Stop()
        {
            Standalone.Quit();
        }
    }
}
