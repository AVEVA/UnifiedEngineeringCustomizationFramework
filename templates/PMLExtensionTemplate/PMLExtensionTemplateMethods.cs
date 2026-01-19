using System;
using System.Windows.Forms;
using Aveva.Core.PMLNet;

namespace PMLExtensionTemplate
{
    [PMLNetCallable()]
    public class PMLExtensionTemplateMethods
    {
        [PMLNetCallable()]
        public PMLExtensionTemplateMethods()
        {
        }

        [PMLNetCallable()]
        public void Assign(PMLExtensionTemplateMethods that)
        {
        }

        [PMLNetCallable()]
        public void ShowMessageBox(string message)
        {
            MessageBox.Show(message);
        }
    }
}

