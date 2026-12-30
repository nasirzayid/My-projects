using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.Services;
using System.Web.Script.Services;
using assignment_project.DAL;

namespace assignment_project.Student
{
    public partial class Quizzes : Page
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
            
            // Add a default item
            ddlResources.Items.Insert(0, new System.Web.UI.WebControls.ListItem("-- Select a Resource --", ""));
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static string GenerateQuiz(int resourceId)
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
                var prompt = $@"Act as an advanced educational assessment generator. Create a high-quality 5-question multiple choice quiz for a student studying the following material.
                            
                            RESOURCE TITLE: {title}
                            CATEGORY: {category}
                            DESCRIPTION: {description}
                            
                            INSTRUCTIONS:
                            1. Questions must specifically test knowledge from the provided context.
                            2. Provide exactly 4 distinct options for each question.
                            3. Identify the correct zero-based index.
                            
                            Return EXCLUSIVELY a JSON object in this format:
                            {{
                              ""questions"": [
                                {{
                                  ""question"": ""string"",
                                  ""options"": [""a"", ""b"", ""c"", ""d""],
                                  ""correctIndex"": 0
                                }}
                              ]
                            }}";

                // 4. Generate & Parse (Strict Sync)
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
                System.Diagnostics.Debug.WriteLine("Quiz Generation Error: " + ex.ToString());
                return $"{{\"error\": \"{ex.Message}\"}}";
            }
        }

        [System.Web.Services.WebMethod]
        [System.Web.Script.Services.ScriptMethod(ResponseFormat = System.Web.Script.Services.ResponseFormat.Json)]
        public static string SaveQuizResult(int resourceId, int score, int total)
        {
            try
            {
                if (System.Web.HttpContext.Current.Session["UserId"] == null) return "{\"success\": false, \"message\": \"Unauthorized\"}";
                
                int studentId = Convert.ToInt32(System.Web.HttpContext.Current.Session["UserId"]);
                string query = "INSERT INTO QuizResults (StudentId, ResourceId, Score, TotalQuestions, CompletedAt) VALUES (@Sid, @Rid, @Score, @Total, GETDATE())";
                
                DatabaseHelper.ExecuteNonQuery(query, new SqlParameter[] {
                    new SqlParameter("@Sid", studentId),
                    new SqlParameter("@Rid", resourceId),
                    new SqlParameter("@Score", score),
                    new SqlParameter("@Total", total)
                });
                
                return "{\"success\": true}";
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Save Quiz Result Error: " + ex.Message);
                return $"{{\"success\": false, \"message\": \"{ex.Message}\"}}";
            }
        }
    }
}
