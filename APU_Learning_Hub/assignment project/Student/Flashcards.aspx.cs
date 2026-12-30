using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.Services;
using System.Web.Script.Services;
using assignment_project.DAL;

namespace assignment_project.Student
{
    public partial class Flashcards : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null || Session["Role"]?.ToString() != "Student")
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadResources();
            }
        }

        private void LoadResources()
        {
            string query = "SELECT ResourceId, Title FROM Resources WHERE IsPublic = 1 ORDER BY Title";
            DataTable dt = DatabaseHelper.ExecuteQuery(query);
            
            ddlResources.DataSource = dt;
            ddlResources.DataBind();
            
            ddlResources.Items.Insert(0, new System.Web.UI.WebControls.ListItem("-- Study from ... --", ""));
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static string GenerateFlashcards(int resourceId)
        {
            try
            {
                // 1. Authenticate
                if (System.Web.HttpContext.Current.Session["UserId"] == null) throw new Exception("Unauthorized");

                // 2. Load Full Resource Metadata
                string query = "SELECT Title, Category, Description FROM Resources WHERE ResourceId = @Id";
                DataTable dt = DatabaseHelper.ExecuteQuery(query, new SqlParameter[] { new SqlParameter("@Id", resourceId) });
                
                if (dt.Rows.Count == 0) return "[]";

                string title = dt.Rows[0]["Title"].ToString();
                string category = dt.Rows[0]["Category"].ToString();
                string description = dt.Rows[0]["Description"].ToString();

                // 3. Construct Robust Prompt
                var prompt = $@"Act as a specialized learning assistant. Create 10 educational flashcards based on the following resource metadata.
                            
                            RESOURCE: {title}
                            CATEGORY: {category}
                            DETAIL: {description}
                            
                            FORMAT REQUIREMENTS:
                            - Return EXCLUSIVELY a JSON object.
                            - The object must have a ""cards"" array.
                            - Each card object must have ""front"" and ""back"".
                            
                            FORMAT:
                            {{
                              ""cards"": [ {{ ""front"": ""..."", ""back"": ""..."" }} ]
                            }}";

                var response = System.Threading.Tasks.Task.Run(() =>
                    assignment_project.DAL.AIHelper.GenerateContentAsync(prompt, true)
                ).GetAwaiter().GetResult();
                
                try {
                    Newtonsoft.Json.Linq.JToken.Parse(response);
                    return response;
                } catch {
                    return "[]";
                }
            }
            catch (Exception ex)
            {
                return $"{{\"error\": \"{ex.Message}\"}}";
            }
        }
    }
}
