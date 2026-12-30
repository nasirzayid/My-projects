using System;
using System.IO;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using assignment_project.DAL;

namespace assignment_project.Admin
{
    public partial class ResourceMonitor : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null || Session["Role"]?.ToString() != "Admin")
            {
                Response.Redirect("~/Login.aspx");
                return;
            }
            if (!IsPostBack) LoadResources();
        }

        private void LoadResources()
        {
            try
            {
                var dt = DatabaseHelper.ExecuteQuery(
                    "SELECT ResourceId, Title, Description, ResourceType, Category, ModuleCode, UploadDate " +
                    "FROM Resources ORDER BY UploadDate DESC");

                rptResources.DataSource = dt;
                rptResources.DataBind();
                lblCount.Text = dt.Rows.Count.ToString();
                lblNoResources.Visible = (dt.Rows.Count == 0);
            }
            catch (SqlException ex) when (ex.Message.Contains("ResourceType"))
            {
                // Auto-fix schema if columns are missing
                VerifySchema();
                LoadResources(); // Retry
            }
        }

        private void VerifySchema()
        {
            try
            {
                // check if ResourceType exists
                DatabaseHelper.ExecuteNonQuery("IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Resources') AND name = 'ResourceType') " +
                    "ALTER TABLE Resources ADD ResourceType NVARCHAR(20) DEFAULT 'File'");

                // check if ResourceUrl exists
                DatabaseHelper.ExecuteNonQuery("IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Resources') AND name = 'ResourceUrl') " +
                    "ALTER TABLE Resources ADD ResourceUrl NVARCHAR(1000) NULL");

                // Update existing
                DatabaseHelper.ExecuteNonQuery("UPDATE Resources SET ResourceType = 'File' WHERE ResourceType IS NULL");
            }
            catch { /* Ignore if it fails again */ }
        }

        protected void btnAddResource_Click(object sender, EventArgs e)
        {
            string title = txtTitle.Text.Trim();
            if (string.IsNullOrEmpty(title))
            {
                ShowStatus("Please enter a resource title.", false);
                return;
            }

            string resourceType = ddlResourceType.SelectedValue;
            string filePath = null;
            string fileType = null;
            string resourceUrl = null;

            if (resourceType == "File")
            {
                if (!fuResource.HasFile)
                {
                    ShowStatus("Please select a file to upload.", false);
                    return;
                }

                // Validate extension
                string[] allowed = { ".pdf", ".doc", ".docx", ".ppt", ".pptx", ".xls", ".xlsx", ".zip", ".png", ".jpg", ".jpeg", ".mp4" };
                string ext = Path.GetExtension(fuResource.FileName).ToLower();
                bool valid = false;
                foreach (var a in allowed) if (ext == a) { valid = true; break; }

                if (!valid)
                {
                    ShowStatus("File type not allowed. Use: PDF, DOC, PPT, XLS, ZIP, PNG, JPG.", false);
                    return;
                }

                string uploadDir = Server.MapPath("~/Uploads/Resources/");
                if (!Directory.Exists(uploadDir)) Directory.CreateDirectory(uploadDir);

                string safeFileName = Guid.NewGuid().ToString() + ext;
                fuResource.SaveAs(Path.Combine(uploadDir, safeFileName));
                filePath = "~/Uploads/Resources/" + safeFileName;
                fileType = ext.TrimStart('.').ToUpper();
            }
            else
            {
                resourceUrl = txtResourceUrl.Text.Trim();
                if (string.IsNullOrEmpty(resourceUrl))
                {
                    ShowStatus("Please enter the URL.", false);
                    return;
                }
                fileType = resourceType;
            }

            string query = @"INSERT INTO Resources 
                (Title, Description, ResourceType, FileType, FilePath, ResourceUrl, Category, ModuleCode, UploadedBy, IsPublic)
                VALUES (@Title, @Desc, @Type, @FileType, @FilePath, @Url, @Cat, @Module, @UploadedBy, 1)";

            var parms = new SqlParameter[]
            {
                new SqlParameter("@Title",      title),
                new SqlParameter("@Desc",       (object)txtDescription.Text.Trim() ?? DBNull.Value),
                new SqlParameter("@Type",       resourceType),
                new SqlParameter("@FileType",   (object)fileType ?? DBNull.Value),
                new SqlParameter("@FilePath",   (object)filePath ?? DBNull.Value),
                new SqlParameter("@Url",        (object)resourceUrl ?? DBNull.Value),
                new SqlParameter("@Cat",        ddlCategory.SelectedValue),
                new SqlParameter("@Module",     txtModuleCode.Text.Trim()),
                new SqlParameter("@UploadedBy", Convert.ToInt32(Session["UserId"]))
            };

            DatabaseHelper.ExecuteNonQuery(query, parms);

            // Reset form
            txtTitle.Text = txtDescription.Text = txtModuleCode.Text = txtResourceUrl.Text = "";
            ddlResourceType.SelectedIndex = 0;

            ShowStatus("✔ Resource added successfully!", true);
            LoadResources();
        }

        protected void btnDeleteResource_Command(object sender, CommandEventArgs e)
        {
            int resourceId = Convert.ToInt32(e.CommandArgument);

            // Try to delete the file from disk if it's an uploaded file
            var row = DatabaseHelper.ExecuteQuery(
                "SELECT FilePath FROM Resources WHERE ResourceId = @Id",
                new SqlParameter[] { new SqlParameter("@Id", resourceId) });

            if (row.Rows.Count > 0 && row.Rows[0]["FilePath"] != DBNull.Value)
            {
                string physPath = Server.MapPath(row.Rows[0]["FilePath"].ToString());
                if (File.Exists(physPath)) File.Delete(physPath);
            }

            DatabaseHelper.ExecuteNonQuery("DELETE FROM Resources WHERE ResourceId = @Id",
                new SqlParameter[] { new SqlParameter("@Id", resourceId) });

            ShowStatus("✔ Resource deleted.", true);
            LoadResources();
        }

        private void ShowStatus(string msg, bool success)
        {
            lblStatus.Text = msg;
            lblStatus.CssClass = "alert d-block mb-3 " + (success ? "alert-success" : "alert-danger");
            lblStatus.Visible = true;
        }
    }
}
