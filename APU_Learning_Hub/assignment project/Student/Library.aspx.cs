using System;
using System.Collections.Generic;
using System.Linq;
using System.Data;
using System.Data.SqlClient;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.UI;
using System.Web.UI.WebControls;
using assignment_project.DAL;
using Newtonsoft.Json;

namespace assignment_project.Student
{
    public partial class Library : Page
    {

        private static readonly HttpClient _httpClient = new HttpClient();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null || Session["Role"]?.ToString() != "Student")
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadBookshelf();
            }
        }

        private void LoadBookshelf()
        {
            int userId = Convert.ToInt32(Session["UserId"]);
            string query = "SELECT * FROM StudentBookshelf WHERE StudentId = @Sid ORDER BY LastUpdated DESC";
            DataTable dt = DatabaseHelper.ExecuteQuery(query, new SqlParameter[] { new SqlParameter("@Sid", userId) });
            
            if (!dt.Columns.Contains("StatusBadge"))
                dt.Columns.Add("StatusBadge", typeof(string));

            foreach (DataRow row in dt.Rows)
            {
                string status = row["Status"]?.ToString() ?? "";
                switch (status)
                {
                    case "Reading": row["StatusBadge"] = "badge-info"; break;
                    case "Completed": row["StatusBadge"] = "badge-success"; break;
                    default: row["StatusBadge"] = "badge-warning"; break;
                }
            }

            rptBookshelf.DataSource = dt;
            rptBookshelf.DataBind();
        }

        protected async void btnSearch_Click(object sender, EventArgs e)
        {
            string query = txtSearch.Text.Trim();
            if (string.IsNullOrEmpty(query)) return;

            try
            {
                string url = $"https://openlibrary.org/search.json?q={Uri.EscapeDataString(query)}&limit=12";
                string json = await _httpClient.GetStringAsync(url);
                dynamic results = Newtonsoft.Json.JsonConvert.DeserializeObject(json);
                
                // Project JArray to a list of standard objects for easier and safer Eval
                // Project JArray to a list of standard objects for easier and safer Eval
                var docs = ((Newtonsoft.Json.Linq.JArray)results.docs).Select(d => new {
                    title = (string)d["title"],
                    author_display = d["author_name"] != null ? string.Join(", ", d["author_name"].ToObject<string[]>()) : "Unknown Author",
                    first_author = d["author_name"] != null && ((Newtonsoft.Json.Linq.JArray)d["author_name"]).Count > 0 ? (string)((Newtonsoft.Json.Linq.JArray)d["author_name"])[0] : "Unknown",
                    cover_i = (string)d["cover_i"] ?? "",
                    ia_id = d["ia"] != null && ((Newtonsoft.Json.Linq.JArray)d["ia"]).Count > 0 ? (string)((Newtonsoft.Json.Linq.JArray)d["ia"])[0] : null
                }).ToList();

                rptSearchResults.DataSource = docs;
                rptSearchResults.DataBind();
                pnlSearchResults.Visible = true;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Search failed: " + ex.Message);
            }
        }

        protected void rptSearchResults_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "Add")
            {
                string[] parts = e.CommandArgument.ToString().Split('|');
                string title = parts[0];
                string author = parts[1];
                string coverId = parts[2];
                int userId = Convert.ToInt32(Session["UserId"]);

                // Check if already in shelf
                string checkQuery = "SELECT COUNT(*) FROM StudentBookshelf WHERE StudentId = @Sid AND BookTitle = @Title";
                int count = Convert.ToInt32(DatabaseHelper.ExecuteScalar(checkQuery, new SqlParameter[] {
                    new SqlParameter("@Sid", userId),
                    new SqlParameter("@Title", title)
                }));

                if (count == 0)
                {
                    string insertQuery = "INSERT INTO StudentBookshelf (StudentId, BookTitle, Author, CoverId, Status, Progress) VALUES (@Sid, @Title, @Author, @CoverId, 'Want to Read', 0)";
                    DatabaseHelper.ExecuteNonQuery(insertQuery, new SqlParameter[] {
                        new SqlParameter("@Sid", userId),
                        new SqlParameter("@Title", title),
                        new SqlParameter("@Author", author),
                        new SqlParameter("@CoverId", coverId)
                    });
                }

                LoadBookshelf();
            }
            else if (e.CommandName == "Read")
            {
                string iaId = e.CommandArgument?.ToString();
                if (!string.IsNullOrEmpty(iaId))
                {
                    ifrReader.Src = $"https://archive.org/embed/{iaId}";
                    pnlReader.Visible = true;
                }
            }
        }

        protected void rptBookshelf_ItemDataBound(object sender, RepeaterItemEventArgs e)
        {
            if (e.Item.ItemType == ListItemType.Item || e.Item.ItemType == ListItemType.AlternatingItem)
            {
                var row = (DataRowView)e.Item.DataItem;
                var divProgressBar = (System.Web.UI.HtmlControls.HtmlGenericControl)e.Item.FindControl("divProgressBar");
                if (divProgressBar != null)
                {
                    int progress = Convert.ToInt32(row["Progress"]);
                    divProgressBar.Style["width"] = progress + "%";
                }
            }
        }

        protected void rptBookshelf_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int shelfId = Convert.ToInt32(e.CommandArgument);
            if (e.CommandName == "Remove")
            {
                DatabaseHelper.ExecuteNonQuery("DELETE FROM StudentBookshelf WHERE ShelfId = @Id", new SqlParameter[] { new SqlParameter("@Id", shelfId) });
                LoadBookshelf();
            }
            else if (e.CommandName == "Update")
            {
                string query = "SELECT Status, Progress FROM StudentBookshelf WHERE ShelfId = @Id";
                DataTable dt = DatabaseHelper.ExecuteQuery(query, new SqlParameter[] { new SqlParameter("@Id", shelfId) });
                if (dt.Rows.Count > 0)
                {
                    ddlStatus.SelectedValue = dt.Rows[0]["Status"].ToString();
                    txtProgress.Text = dt.Rows[0]["Progress"].ToString();
                    hdnSelectedShelfId.Value = shelfId.ToString();
                    pnlUpdateModal.Visible = true;
                }
            }
        }

        protected void btnSaveProgress_Click(object sender, EventArgs e)
        {
            int shelfId = Convert.ToInt32(hdnSelectedShelfId.Value);
            string status = ddlStatus.SelectedValue;
            int progress = string.IsNullOrEmpty(txtProgress.Text) ? 0 : Convert.ToInt32(txtProgress.Text);
            
            if (status == "Completed") progress = 100;

            string query = "UPDATE StudentBookshelf SET Status = @Status, Progress = @Progress, LastUpdated = GETDATE() WHERE ShelfId = @Id";
            DatabaseHelper.ExecuteNonQuery(query, new SqlParameter[] {
                new SqlParameter("@Status", status),
                new SqlParameter("@Progress", progress),
                new SqlParameter("@Id", shelfId)
            });

            pnlUpdateModal.Visible = false;
            LoadBookshelf();
        }

        protected void btnCancel_Click(object sender, EventArgs e)
        {
            pnlUpdateModal.Visible = false;
        }


        protected void btnCloseReader_Click(object sender, EventArgs e)
        {
            pnlReader.Visible = false;
            ifrReader.Src = "about:blank";
        }

    }
}
