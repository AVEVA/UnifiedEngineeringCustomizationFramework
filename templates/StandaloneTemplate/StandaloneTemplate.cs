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

            string projectName;
            string userName;
            string password;
            string mdbName;
            int moduleNumber;

            // Check if command line arguments are provided
            if (args.Length >= 5)
            {
                // Use command line arguments
                projectName = args[0];
                userName = args[1];
                password = args[2];
                mdbName = args[3];
                
                if (!int.TryParse(args[4], out moduleNumber))
                {
                    Console.WriteLine("Invalid module number. Using default (78 - Model).");
                    moduleNumber = 78;
                }
            }
            else
            {
                // Interactive mode - prompt for values
                Console.WriteLine("No arguments provided. Enter project details:");
                Console.WriteLine();

                Console.Write("Project Name: ");
                projectName = Console.ReadLine();

                Console.Write("User Name: ");
                userName = Console.ReadLine();

                Console.Write("Password: ");
                password = ReadPassword();
                Console.WriteLine();

                Console.Write("MDB Name: ");
                mdbName = Console.ReadLine();

                Console.Write("Module Number (default 1): ");
                string moduleInput = Console.ReadLine();
                if (string.IsNullOrWhiteSpace(moduleInput) || !int.TryParse(moduleInput, out moduleNumber))
                {
                    moduleNumber = 1;
                    Console.WriteLine("Using default module number: 78");
                }

                Console.WriteLine();
            }

            Standalone.Start(moduleNumber);

            // Open the project
            if (!Standalone.Open(
                    projectName,
                    userName,
                    password,
                    mdbName,
                    out var error))
            {
                Console.WriteLine("Failed to open project:");
                error.Output();
                Standalone.Quit();
                Environment.Exit(1);
            }

            Console.WriteLine("Successfully opened project.");

            // Perform your database operations here
            PerformDatabaseOperations();

            // Close the project
            Project.CurrentProject.Close();
            Console.WriteLine("Project closed.");

            Standalone.Quit();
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

        /// <summary>
        /// Reads a password from the console without displaying it.
        /// </summary>
        /// <returns>The password entered by the user</returns>
        private static string ReadPassword()
        {
            string password = "";
            ConsoleKeyInfo key;

            do
            {
                key = Console.ReadKey(true);

                // Backspace handling
                if (key.Key == ConsoleKey.Backspace && password.Length > 0)
                {
                    password = password.Substring(0, password.Length - 1);
                    Console.Write("\b \b");
                }
                // Normal character input
                else if (!char.IsControl(key.KeyChar))
                {
                    password += key.KeyChar;
                    Console.Write("*");
                }
            } while (key.Key != ConsoleKey.Enter);

            return password;
        }
    }
}
