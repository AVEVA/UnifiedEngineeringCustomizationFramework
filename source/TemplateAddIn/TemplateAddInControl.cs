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
            // TemplateControl
            // 
            this.Name = "TemplateControl";
            this.Size = new System.Drawing.Size(391, 316);
            this.ResumeLayout(false);

        }
    }
}
