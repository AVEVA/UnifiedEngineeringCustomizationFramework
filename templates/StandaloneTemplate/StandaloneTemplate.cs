using System;

using Aveva.Core.Database;
using Aveva.Core.Utilities.CommandLine;
using Aveva.E3D.Standalone;

namespace StandaloneTemplate
{
    /// <summary>
    /// Standalone E3D Application Template
    /// This template demonstrates how to run E3D database operations without the full E3D UI.
    /// </summary>
    public class StandaloneTemplate
    {
        /// <summary>
        /// The main entry point for the standalone application.
        /// </summary>
        /// <param name="args">Command line arguments</param>
        [STAThread]
        public static void Main(string[] args)
        {
            Console.WriteLine($"Started standalone application: {string.Join(" ", args)}");

            // Initialize the standalone helper
            var helper = new StandaloneHelper();
            var e3dConfig = helper.SetEnvironment();
            helper.Start();

            // Open the project
            if (!Standalone.Open(
                    e3dConfig["PROJECTNAME"],
                    e3dConfig["USER"],
                    e3dConfig["AUTH"],
                    e3dConfig["MDB"],
                    out var error))
            {
                Console.WriteLine("Failed to open project:");
                error.Output();
                helper.Stop();
                Environment.Exit(1);
            }

            Console.WriteLine("Successfully opened project.");

            // Perform your database operations here
            PerformDatabaseOperations();

            // Close the project
            Project.CurrentProject.Close();
            Console.WriteLine("Project closed.");

            helper.Stop();
            Console.WriteLine("Standalone application finished.");
            Environment.Exit(0);
        }

        /// <summary>
        /// Performs database operations. Customize this method for your specific needs.
        /// </summary>
        private static void PerformDatabaseOperations()
        {
            // Example: Navigate to Design world
            var eleWorld = MDB.CurrentMDB.GetFirstWorld(DbType.Design);
            if (eleWorld == null || !eleWorld.IsValid)
            {
                Console.WriteLine("Failed to get Design world");
                return;
            }

            // Read the world name
            var worldName = eleWorld.GetString(DbAttributeInstance.NAME);
            Console.WriteLine($"Design World Name: {worldName}");

            // Example: Navigate to a named element
            var elementName = "/100-B-1";  // Change this to your element name
            var element = DbElement.GetElement(elementName);
            if (element != null && element.IsValid)
            {
                var description = element.GetString(DbAttributeInstance.DESC);
                Console.WriteLine($"Element {elementName} description: {description}");

                // Example: Modify an attribute
                // element.SetAttribute(DbAttributeInstance.DESC, "New Description");
            }
            else
            {
                Console.WriteLine($"Element {elementName} not found");
            }

            // Example: Run PML command
            var commandString = "!!MYSESSION = CURRENT SESSION";
            var command = Command.CreateCommand(commandString);
            command.RunInPdms();

            commandString = "!!MYMDB = !!MYSESSION.mdb().name";
            command = Command.CreateCommand(commandString);
            command.RunInPdms();
            var mdbName = command.GetPMLVariableString("MYMDB");
            Console.WriteLine($"Current MDB: {mdbName}");

            // Example: Save work (uncomment when you want to persist changes)
            // MDB.CurrentMDB.SaveWork("Savework by standalone .NET application");
        }
    }
}
