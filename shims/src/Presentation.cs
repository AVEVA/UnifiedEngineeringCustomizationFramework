using System;
using Aveva.Core.Database;

namespace Aveva.Core.Presentation
{
    public delegate void CurrentElementChangedEventHandler(object sender, CurrentElementChangedEventArgs e);

    public class CurrentElementChangedEventArgs : EventArgs
    {
        public DbElement Element { get; set; } = new DbElement();
    }

    public static class CurrentElement
    {
        private static DbElement s_element = new DbElement();

        public static event CurrentElementChangedEventHandler CurrentElementChanged;

        public static DbElement Element
        {
            get => s_element;
            set
            {
                s_element = value;
                CurrentElementChanged?.Invoke(null, new CurrentElementChangedEventArgs { Element = value });
            }
        }
    }

    public delegate void DbChangesEventHandler(object sender, DbChangesEventArgs e);

    public class DbChangesEventArgs : EventArgs
    {
        public ChangeList ChangeList { get; } = new ChangeList();
    }

    public class ChangeList
    {
        public DbElement[] GetCreations()
        {
            return Array.Empty<DbElement>();
        }

        public DbElement[] GetDeletions()
        {
            return Array.Empty<DbElement>();
        }

        public DbElement[] GetMemberChanges()
        {
            return Array.Empty<DbElement>();
        }

        public DbElement[] GetModified()
        {
            return Array.Empty<DbElement>();
        }
    }

    public static class DatabaseService
    {
        public static event DbChangesEventHandler Changes;

        public static void RaiseChanges()
        {
            Changes?.Invoke(null, new DbChangesEventArgs());
        }
    }
}