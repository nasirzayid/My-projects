using System;
using System.Data;
using System.Data.SqlClient;
using System.Text;
using System.Web.UI;
using System.Web.UI.WebControls;
using assignment_project.DAL;

namespace assignment_project.Student
{
    public partial class Resources : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null || Session["Role"] == null || Session["Role"].ToString() != "Student")
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            if (!IsPostBack)
                LoadResources();
        }

        private void LoadResources()
        {
            try
            {
                string query = "SELECT ResourceId, Title, Description, ResourceType, FileType, FilePath, ResourceUrl, Category, ModuleCode, UploadDate FROM Resources WHERE IsPublic = 1";
                var parameters = new System.Collections.Generic.List<SqlParameter>();

                if (!string.IsNullOrEmpty(txtSearch.Text.Trim()))
                {
                    query += " AND (Title LIKE @Search OR Description LIKE @Search OR ModuleCode LIKE @Search)";
                    parameters.Add(new SqlParameter("@Search", "%" + txtSearch.Text.Trim() + "%"));
                }

                if (!string.IsNullOrEmpty(ddlCategory.SelectedValue))
                {
                    query += " AND Category = @Category";
                    parameters.Add(new SqlParameter("@Category", ddlCategory.SelectedValue));
                }

                if (!string.IsNullOrEmpty(ddlType.SelectedValue))
                {
                    query += " AND ResourceType = @Type";
                    parameters.Add(new SqlParameter("@Type", ddlType.SelectedValue));
                }

                query += " ORDER BY UploadDate DESC";

                DataTable dt = DatabaseHelper.ExecuteQuery(query, parameters.ToArray());
                rptResources.DataSource = dt;
                rptResources.DataBind();
                pnlNoResources.Visible = (dt.Rows.Count == 0);
            }
            catch (SqlException ex)
            {
                // General error handling
                System.Diagnostics.Debug.WriteLine("SQL Error: " + ex.Message);
            }
        }

        private void VerifySchema()
        {
            try
            {
                DatabaseHelper.ExecuteNonQuery("IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Resources') AND name = 'ResourceType') " +
                    "ALTER TABLE Resources ADD ResourceType NVARCHAR(20) DEFAULT 'File'");
                DatabaseHelper.ExecuteNonQuery("IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Resources') AND name = 'ResourceUrl') " +
                    "ALTER TABLE Resources ADD ResourceUrl NVARCHAR(1000) NULL");
                DatabaseHelper.ExecuteNonQuery("UPDATE Resources SET ResourceType = 'File' WHERE ResourceType IS NULL");

                // New Study Tables
                DatabaseHelper.ExecuteNonQuery("IF OBJECT_ID('dbo.StudentNotes', 'U') IS NULL " +
                    "CREATE TABLE StudentNotes (NoteId INT PRIMARY KEY IDENTITY(1,1), StudentId INT, ResourceId INT NULL, Title NVARCHAR(200), Content NVARCHAR(MAX), LastUpdated DATETIME DEFAULT GETDATE())");

                DatabaseHelper.ExecuteNonQuery("IF OBJECT_ID('dbo.Flashcards', 'U') IS NULL " +
                    "CREATE TABLE Flashcards (CardId INT PRIMARY KEY IDENTITY(1,1), StudentId INT, ResourceId INT NULL, FrontText NVARCHAR(1000), BackText NVARCHAR(1000), CreatedAt DATETIME DEFAULT GETDATE())");

                DatabaseHelper.ExecuteNonQuery("IF OBJECT_ID('dbo.ResourceAccesses', 'U') IS NULL " +
                    "CREATE TABLE ResourceAccesses (AccessId INT PRIMARY KEY IDENTITY(1,1), StudentId INT, ResourceId INT, AccessDate DATETIME DEFAULT GETDATE())");
            }
            catch { }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            if (!string.IsNullOrEmpty(txtSearch.Text.Trim()))
            {
                ddlCategory.SelectedIndex = 0;
                ddlType.SelectedIndex = 0;
            }
            LoadResources();
        }
        protected void Filter_Changed(object sender, EventArgs e) => LoadResources();

        /// <summary>Converts a YouTube watch URL into an embed URL.</summary>
        public string GetEmbedUrl(string url)
        {
            if (string.IsNullOrEmpty(url)) return "";
            // Handle youtu.be short links
            if (url.Contains("youtu.be/"))
            {
                var id = url.Split('/')[url.Split('/').Length - 1].Split('?')[0];
                return "https://www.youtube.com/embed/" + id;
            }
            // Handle ?v= parameter
            if (url.Contains("v="))
            {
                var idPart = url.Split(new[] { "v=" }, StringSplitOptions.None)[1];
                return "https://www.youtube.com/embed/" + idPart.Split('&')[0];
            }
            // Already an embed URL
            return url;
        }

        /// <summary>Returns the appropriate HTML action button based on resource type.</summary>
        public string GetActionButton(string resourceType, object resourceUrl, object filePath, object resourceId, string title)
        {
            if (resourceType == "YouTube")
                return ""; // YouTube is already embedded above

            if (resourceType == "Link")
            {
                string url = resourceUrl?.ToString() ?? "#";
                return $"<a href='{Server.HtmlEncode(url)}' target='_blank' class='btn btn-sm btn-success'>" +
                       "<i class='fas fa-external-link-alt'></i> Open Link</a>";
            }

            // File type — serve it via direct path if public
            if (filePath != null && filePath != DBNull.Value && !string.IsNullOrEmpty(filePath.ToString()))
            {
                string resolvedPath = filePath.ToString().Replace("~/", "/");
                return $"<a href='{Server.HtmlEncode(resolvedPath)}' target='_blank' class='btn btn-sm btn-primary'>" +
                       "<i class='fas fa-download'></i> Open / Download</a>";
            }

            return "<span class='text-muted small'>File not found</span>";
        }
        [System.Web.Services.WebMethod]
        [System.Web.Script.Services.ScriptMethod(ResponseFormat = System.Web.Script.Services.ResponseFormat.Json)]
        public static async System.Threading.Tasks.Task<string> AskAITutor(string userMessage, string context)
        {
            try
            {
                var fullPrompt = $"You are a helpful university AI tutor for APU. Help the student understand the following resource. {(string.IsNullOrEmpty(context) ? "" : "Context: " + context + ". ")} Question: {userMessage}";
                var response = await AIHelper.GenerateContentAsync(fullPrompt);
                return response;
            }
            catch (Exception ex)
            {
                return $"{{\"error\": \"{ex.Message}\"}}";
            }
        }
    }
}
