using System.Windows.Forms;
using Aveva.ApplicationFramework;

namespace TemplateAddIn
{
    public class TemplateAddInControl : UserControl
    {

        /// <summary>
        /// The dependency resolver.
        /// </summary>
        private readonly IDependencyResolver _dependencyResolver;

        /// <summary>
        /// Constructor.
        /// </summary>
        /// <param name="dependencyResolver">The dependency resolver.</param>
        public TemplateAddInControl(IDependencyResolver dependencyResolver)
        {
            _dependencyResolver = dependencyResolver;

            InitializeComponent();
        }

        private void InitializeComponent()
        {
            this.SuspendLayout();
            // 
            // TemplateAddInControl
            // 
            this.Name = "TemplateAddInControl";
            this.Size = new System.Drawing.Size(300, 700);
            this.ResumeLayout(false);

        }
    }
}
