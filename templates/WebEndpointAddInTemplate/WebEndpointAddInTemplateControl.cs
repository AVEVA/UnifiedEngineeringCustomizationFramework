using System;
using System.Data;
using System.Globalization;
using System.Text;
using System.Windows.Forms;
using Aveva.ApplicationFramework;
using Newtonsoft.Json.Linq;

namespace WebEndpointAddInTemplate
{
    public class WebEndpointAddInTemplateControl : UserControl
    {
        private Button btnConnect;
        private TextBox txtUrl;
        private DataGridView gridOutput;
        private Button btnUpdate;

        /// <summary>
        /// The dependency resolver.
        /// </summary>
        private readonly IDependencyResolver _dependencyResolver;

        /// <summary>
        /// Constructor.
        /// </summary>
        /// <param name="dependencyResolver">The dependency resolver.</param>
        public WebEndpointAddInTemplateControl(IDependencyResolver dependencyResolver)
        {
            _dependencyResolver = dependencyResolver;

            InitializeComponent();
        }

        private void InitializeComponent()
        {
            this.btnConnect = new System.Windows.Forms.Button();
            this.txtUrl = new System.Windows.Forms.TextBox();
            this.gridOutput = new System.Windows.Forms.DataGridView();
            this.btnUpdate = new System.Windows.Forms.Button();
            ((System.ComponentModel.ISupportInitialize)(this.gridOutput)).BeginInit();
            this.SuspendLayout();
            // 
            // btnConnect
            // 
            this.btnConnect.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.btnConnect.Location = new System.Drawing.Point(255, 18);
            this.btnConnect.Name = "btnConnect";
            this.btnConnect.Size = new System.Drawing.Size(75, 23);
            this.btnConnect.TabIndex = 0;
            this.btnConnect.Text = "Connect";
            this.btnConnect.UseVisualStyleBackColor = true;
            this.btnConnect.Click += new System.EventHandler(this.btnConnect_Click);
            // 
            // txtUrl
            // 
            this.txtUrl.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.txtUrl.Location = new System.Drawing.Point(12, 18);
            this.txtUrl.Name = "txtUrl";
            this.txtUrl.Size = new System.Drawing.Size(237, 20);
            this.txtUrl.TabIndex = 1;
            // 
            // gridOutput
            // 
            this.gridOutput.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) 
            | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.gridOutput.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            this.gridOutput.Location = new System.Drawing.Point(12, 62);
            this.gridOutput.Name = "gridOutput";
            this.gridOutput.Size = new System.Drawing.Size(318, 536);
            this.gridOutput.TabIndex = 2;
            // 
            // btnUpdate
            // 
            this.btnUpdate.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Right)));
            this.btnUpdate.Location = new System.Drawing.Point(255, 614);
            this.btnUpdate.Name = "btnUpdate";
            this.btnUpdate.Size = new System.Drawing.Size(75, 23);
            this.btnUpdate.TabIndex = 3;
            this.btnUpdate.Text = "Update";
            this.btnUpdate.UseVisualStyleBackColor = true;
            this.btnUpdate.Click += new System.EventHandler(this.btnUpdate_Click);
            // 
            // WebEndpointAddInTemplateControl
            // 
            this.Controls.Add(this.btnUpdate);
            this.Controls.Add(this.gridOutput);
            this.Controls.Add(this.txtUrl);
            this.Controls.Add(this.btnConnect);
            this.Name = "WebEndpointAddInTemplateControl";
            this.Size = new System.Drawing.Size(350, 652);
            ((System.ComponentModel.ISupportInitialize)(this.gridOutput)).EndInit();
            this.ResumeLayout(false);
            this.PerformLayout();

        }

        private void btnConnect_Click(object sender, EventArgs e)
        {
            string json = GenerateRandomJson(); // this should call a real web endpoint
            BindJsonToGrid(json);
        }

        private string GenerateRandomJson()
        {
            Random random = new Random();
            StringBuilder builder = new StringBuilder();

            builder.Append("{");
            builder.AppendFormat(CultureInfo.InvariantCulture, "\"requestId\":\"REQ-{0}\",", random.Next(1000, 9999));
            builder.AppendFormat(CultureInfo.InvariantCulture, "\"name\":\"Endpoint {0}\",", random.Next(1, 100));
            builder.AppendFormat(CultureInfo.InvariantCulture, "\"isActive\":{0},", random.Next(0, 2) == 0 ? "false" : "true");
            builder.AppendFormat(CultureInfo.InvariantCulture, "\"count\":{0},", random.Next(5, 25));
            builder.AppendFormat(CultureInfo.InvariantCulture, "\"score\":{0},", (random.NextDouble() * 100).ToString("0.00", CultureInfo.InvariantCulture));
            builder.Append("\"tags\":[");
            builder.AppendFormat(CultureInfo.InvariantCulture, "\"tag-{0}\",\"tag-{1}\",\"tag-{2}\"],", random.Next(1, 9), random.Next(10, 19), random.Next(20, 29));
            builder.Append("\"metrics\":{");
            builder.AppendFormat(CultureInfo.InvariantCulture, "\"temperature\":{0},", (random.NextDouble() * 50).ToString("0.0", CultureInfo.InvariantCulture));
            builder.AppendFormat(CultureInfo.InvariantCulture, "\"pressure\":{0},", (90 + (random.NextDouble() * 20)).ToString("0.0", CultureInfo.InvariantCulture));
            builder.AppendFormat(CultureInfo.InvariantCulture, "\"status\":\"{0}\"", random.Next(0, 2) == 0 ? "ok" : "warning");
            builder.Append("},");
            builder.Append("\"items\":[");
            builder.AppendFormat(CultureInfo.InvariantCulture, "{{\"id\":{0},\"value\":\"Value {1}\"}},", random.Next(100, 999), random.Next(1, 50));
            builder.AppendFormat(CultureInfo.InvariantCulture, "{{\"id\":{0},\"value\":\"Value {1}\"}}", random.Next(100, 999), random.Next(51, 99));
            builder.Append("],");
            builder.Append("\"history\":[");
            builder.AppendFormat(CultureInfo.InvariantCulture, "{0},{1},{2}", random.Next(1, 10), random.Next(10, 20), random.Next(20, 30));
            builder.Append("]");
            builder.Append("}");

            return builder.ToString();
        }

        private void BindJsonToGrid(string json)
        {
            DataTable table = new DataTable();
            table.Columns.Add("Path");
            table.Columns.Add("Type");
            table.Columns.Add("Value");

            JToken root = JToken.Parse(json);
            AddJsonRows(root, "$", table);

            this.gridOutput.AutoGenerateColumns = true;
            this.gridOutput.DataSource = table;
        }

        private void AddJsonRows(JToken token, string path, DataTable table)
        {
            if (token.Type == JTokenType.Object)
            {
                table.Rows.Add(path, token.Type.ToString(), "(object)");

                foreach (JProperty property in ((JObject)token).Properties())
                {
                    AddJsonRows(property.Value, path + "." + property.Name, table);
                }

                return;
            }

            if (token.Type == JTokenType.Array)
            {
                JArray array = (JArray)token;
                table.Rows.Add(path, token.Type.ToString(), array.Count.ToString(CultureInfo.InvariantCulture) + " item(s)");

                int index = 0;
                foreach (JToken item in array)
                {
                    AddJsonRows(item, string.Format(CultureInfo.InvariantCulture, "{0}[{1}]", path, index), table);
                    index++;
                }

                return;
            }

            table.Rows.Add(path, token.Type.ToString(), GetTokenValue(token));
        }

        private static string GetTokenValue(JToken token)
        {
            switch (token.Type)
            {
                case JTokenType.String:
                    return token.Value<string>();
                case JTokenType.Integer:
                case JTokenType.Float:
                case JTokenType.Boolean:
                    return token.ToString();
                case JTokenType.Null:
                    return "null";
                default:
                    return string.Empty;
            }
        }

        private void btnUpdate_Click(object sender, EventArgs e)
        {
            // to do, add code in here to work with your json to update your project as needed. You can access the current json from the grid by iterating through the rows and reconstructing the json, or you can maintain a separate variable to hold the current json and update it as needed.
        }
    }
}
