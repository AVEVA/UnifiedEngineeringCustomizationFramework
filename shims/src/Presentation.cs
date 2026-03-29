using System;
using System.Collections;
using System.Windows.Forms;
using Aveva.ApplicationFramework.Presentation;
using Aveva.Core.Database;
using Aveva.Core.PMLNet;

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

    public class NetDataSource
    {
        public NetDataSource(string tableName, Hashtable attributes, Hashtable titles, Hashtable items)
        {
        }
    }

    public class NetGridControl : Control
    {
        public bool allGridEvents { get; set; }

        public bool ColumnExcelFilter { get; set; }

        public bool ColumnSummaries { get; set; }

        public bool EditableGrid { get; set; }

        public bool ErrorIcon { get; set; }

        public bool ExtendLastColumn { get; set; }

        public bool FixedHeaders { get; set; }

        public bool FixedRows { get; set; }

        public int GridHeight { get; set; }

        public bool HeaderSort { get; set; }

        public bool HideGroupByBox { get; set; }

        public bool OutlookGroupStyle { get; set; }

        public bool RowAddDeleteGrid { get; set; }

        public bool ScrollSelectedRowToView { get; set; }

        public bool SingleRowSelection { get; set; }

        public bool Updates { get; set; }

        public MenuTool PopupMenu { get; set; }

        public MenuTool PopupMenuHeader { get; set; }

        public event PMLNetDelegate.PMLNetEventHandler AfterSelectChange;

        public void BindToDataSource(NetDataSource dataSource)
        {
        }

        public void setNameColumnImage()
        {
        }

        public void saveGridToExcel(string path)
        {
        }

        public void printPreview()
        {
        }

        public void setRowColor(double row, string colour)
        {
        }
    }
}