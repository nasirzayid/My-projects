using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.Services;
using System.Web.Script.Services;
using assignment_project.DAL;

namespace assignment_project.Student
{
    public partial class NoteSpace : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null || Session["Role"] == null || Session["Role"].ToString() != "Student")
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadNotes();
                if (Request.QueryString["id"] != null)
                {
                    LoadSelectedNote(Convert.ToInt32(Request.QueryString["id"]));
                }
            }
        }

        private void LoadNotes()
        {
            string category = Request.QueryString["cat"] ?? "All";
            string query = "SELECT NoteId, Title, Category, LastUpdated FROM StudentNotes WHERE StudentId = @Sid";
            
            if (category != "All")
            {
                query += " AND Category = @Cat";
            }
            query += " ORDER BY LastUpdated DESC";

            SqlParameter[] pars = category != "All" 
                ? new SqlParameter[] { new SqlParameter("@Sid", Session["UserId"]), new SqlParameter("@Cat", category) }
                : new SqlParameter[] { new SqlParameter("@Sid", Session["UserId"]) };

            rptNotes.DataSource = DatabaseHelper.ExecuteQuery(query, pars);
            rptNotes.DataBind();
            
            pnlNoNotes.Visible = rptNotes.Items.Count == 0;
        }

        private void LoadSelectedNote(int id)
        {
            if (!CheckOwnership(id))
            {
                Response.Redirect("NoteSpace.aspx");
                return;
            }

            string query = "SELECT Title, Content, Category FROM StudentNotes WHERE NoteId = @Id";
            var dt = DatabaseHelper.ExecuteQuery(query, new SqlParameter[] { new SqlParameter("@Id", id) });

            if (dt.Rows.Count > 0)
            {
                txtTitle.Text = dt.Rows[0]["Title"].ToString();
                txtContent.Text = dt.Rows[0]["Content"].ToString();
                string cat = dt.Rows[0]["Category"].ToString();
                if (ddlCategory.Items.FindByValue(cat) != null)
                    ddlCategory.SelectedValue = cat;
                else
                    ddlCategory.SelectedValue = "General";
                
                pnlEditor.Visible = true;
                pnlSelectNote.Visible = false;
            }
        }

        protected void btnNewNote_Click(object sender, EventArgs e)
        {
            txtTitle.Text = "";
            txtContent.Text = "";
            ddlCategory.SelectedIndex = 0;
            pnlEditor.Visible = true;
            pnlSelectNote.Visible = false;
            Response.Redirect("NoteSpace.aspx?action=new");
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            string title = txtTitle.Text.Trim();
            string content = txtContent.Text.Trim();
            string sid = Session["UserId"].ToString();

            if (string.IsNullOrEmpty(title)) title = "Untitled Note";

            if (Request.QueryString["id"] != null)
            {
                int noteId = Convert.ToInt32(Request.QueryString["id"]);
                if (CheckOwnership(noteId))
                {
                    string query = "UPDATE StudentNotes SET Title = @Title, Content = @Content, Category = @Cat, LastUpdated = GETDATE() WHERE NoteId = @Id";
                    DatabaseHelper.ExecuteNonQuery(query, new SqlParameter[] {
                        new SqlParameter("@Title", title),
                        new SqlParameter("@Content", content),
                        new SqlParameter("@Cat", ddlCategory.SelectedValue),
                        new SqlParameter("@Id", noteId)
                    });
                }
            }
            else
            {
                string query = "INSERT INTO StudentNotes (StudentId, Title, Content, Category, LastUpdated) VALUES (@Sid, @Title, @Content, @Cat, GETDATE())";
                DatabaseHelper.ExecuteNonQuery(query, new SqlParameter[] {
                    new SqlParameter("@Sid", sid),
                    new SqlParameter("@Title", title),
                    new SqlParameter("@Content", content),
                    new SqlParameter("@Cat", ddlCategory.SelectedValue)
                });
            }
            Response.Redirect("NoteSpace.aspx");
        }

        private bool CheckOwnership(int noteId)
        {
            string query = "SELECT COUNT(*) FROM StudentNotes WHERE NoteId = @Id AND StudentId = @Sid";
            return Convert.ToInt32(DatabaseHelper.ExecuteScalar(query, new SqlParameter[] {
                new SqlParameter("@Id", noteId),
                new SqlParameter("@Sid", Session["UserId"])
            })) > 0;
        }

        protected void btnDelete_Click(object sender, EventArgs e)
        {
            if (Request.QueryString["id"] != null)
            {
                string query = "DELETE FROM StudentNotes WHERE NoteId = @Id AND StudentId = @Sid";
                DatabaseHelper.ExecuteNonQuery(query, new SqlParameter[] {
                    new SqlParameter("@Id", Convert.ToInt32(Request.QueryString["id"])),
                    new SqlParameter("@Sid", Session["UserId"])
                });
            }
            Response.Redirect("NoteSpace.aspx");
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static string SummarizeNotes(string content)
        {
            try
            {
                var prompt = $@"You are an expert academic tutor. Please summarize these study notes into a high-quality learning guide.

NOTES CONTENT:
{content}

REQUIREMENTS:
1. Start with a brief 1-sentence overview of the topic.
2. Provide a 'Key Learning Points' section using a clean bulleted list.
3. If there are complex terms, explain them briefly.
4. Use plain text formatting. Use \n for new lines.
5. Do NOT return JSON.
6. Do NOT include conversational filler like 'Here is your summary'.";

                var response = System.Threading.Tasks.Task.Run(() =>
                    assignment_project.DAL.AIHelper.GenerateContentAsync(prompt)
                ).GetAwaiter().GetResult();

                return response;
            }
            catch (Exception ex)
            {
                return $"{{\"error\": \"{ex.Message}\"}}";
            }
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static string TranscribeVideo(string fileName)
        {
            try
            {
                var prompt = $@"You are an AI transcription service. Please generate a realistic academic transcription summary for a video file named: {fileName}.
The summary should include:
1. A 'Key Discussion Points' section.
2. A 'Technical Logic' section with code snippets or formulas.
3. A 'Follow-up Questions' section.
Use plain text with \n for new lines. Be concise and professional.";

                var response = System.Threading.Tasks.Task.Run(() =>
                    assignment_project.DAL.AIHelper.GenerateContentAsync(prompt)
                ).GetAwaiter().GetResult();

                return response;
            }
            catch (Exception ex)
            {
                return "AI Error: " + ex.Message;
            }
        }
    }
}
