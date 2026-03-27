using System;
using System.Data;
using System.Globalization;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;
using Aveva.ApplicationFramework;
using Aveva.Core.Utilities.AvevaConnect;
using Newtonsoft.Json.Linq;

namespace ConnectWebEndpointAddinTemplate
{
    public class ConnectWebEndpointAddinTemplateControl : UserControl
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
        public ConnectWebEndpointAddinTemplateControl(IDependencyResolver dependencyResolver)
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
            this.txtUrl.Text = "https://jsonplaceholder.typicode.com/users";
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
            // ConnectWebEndpointAddinTemplateControl
            // 
            this.Controls.Add(this.btnUpdate);
            this.Controls.Add(this.gridOutput);
            this.Controls.Add(this.txtUrl);
            this.Controls.Add(this.btnConnect);
            this.Name = "ConnectWebEndpointAddinTemplateControl";
            this.Size = new System.Drawing.Size(350, 652);
            ((System.ComponentModel.ISupportInitialize)(this.gridOutput)).EndInit();
            this.ResumeLayout(false);
            this.PerformLayout();

        }

        private async void btnConnect_Click(object sender, EventArgs e)
        {
            try
            {
                string url = string.IsNullOrWhiteSpace(txtUrl.Text) 
                    ? "https://jsonplaceholder.typicode.com/users" 
                    : txtUrl.Text;

                btnConnect.Enabled = false;
                btnConnect.Text = "Loading...";

                string json = await FetchJsonFromUrl(url);
                BindJsonToGrid(json);

                btnConnect.Text = "Connect";
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Error fetching data: {ex.Message}", "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                btnConnect.Text = "Connect";
            }
            finally
            {
                btnConnect.Enabled = true;
            }
        }

        private async Task<string> FetchJsonFromUrl(string url)
        {
            var accessToken = CoreConnectManager.GetAccessToken();

            using (var client = new HttpClient())
            using (var request = new HttpRequestMessage(HttpMethod.Get, url))
            {
                client.Timeout = TimeSpan.FromSeconds(30);
                request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", accessToken);
                request.Headers.Accept.Add(new MediaTypeWithQualityHeaderValue("application/json"));

                using (var response = await client.SendAsync(request))
                {
                    response.EnsureSuccessStatusCode();
                    return await response.Content.ReadAsStringAsync();
                }
            }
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
