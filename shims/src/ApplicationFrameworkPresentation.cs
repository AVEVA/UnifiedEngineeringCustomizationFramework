using System.Collections.Generic;

namespace Aveva.ApplicationFramework.Presentation
{
    public class Command
    {
        public string Key { get; set; }

        public IList<string> List { get; } = new List<string>();

        public object Value { get; set; }

        public virtual void Execute()
        {
        }
    }
}