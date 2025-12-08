using System.Windows.Forms;

namespace TemplateAddIn
{
    public class TemplateAddInControl : UserControl
    {
        public TemplateAddInControl()
        {
            Dock = DockStyle.Fill;
        }

        private void InitializeComponent()
        {
            this.SuspendLayout();
            // 
            // TemplateAddInControl
            // 
            this.Name = "TemplateAddInControl";
            this.Size = new System.Drawing.Size(391, 316);
            this.ResumeLayout(false);

        }
    }
}
