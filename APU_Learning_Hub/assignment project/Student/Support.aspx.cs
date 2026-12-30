using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using assignment_project.DAL;

namespace assignment_project.Student
{
    public partial class Support : Page
    {

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null)
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadMyTickets();
            }
        }

        protected void gvMyTickets_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow)
            {
                var row = (DataRowView)e.Row.DataItem;
                var btnViewReply = (Button)e.Row.FindControl("btnViewReply");
                if (btnViewReply != null)
                {
                    object reply = row["AdminReply"];
                    bool hasReply = (reply != DBNull.Value && reply != null);
                    btnViewReply.Enabled = hasReply;
                    
                    string msg = hasReply ? reply.ToString() : "No response yet";
                    btnViewReply.OnClientClick = string.Format("return showSupportReply('{0}');", 
                        System.Web.HttpUtility.JavaScriptStringEncode(msg));
                }
            }
        }

        private void LoadMyTickets()
        {
            int userId = Convert.ToInt32(Session["UserId"]);
            string query = "SELECT * FROM SupportTickets WHERE UserId = @Uid ORDER BY CreatedAt DESC";
            gvMyTickets.DataSource = DatabaseHelper.ExecuteQuery(query, new SqlParameter[] { new SqlParameter("@Uid", userId) });
            gvMyTickets.DataBind();
        }

        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            string subject = txtSubject.Text.Trim();
            string description = txtDescription.Text.Trim();
            int userId = Convert.ToInt32(Session["UserId"]);

            if (string.IsNullOrEmpty(subject) || string.IsNullOrEmpty(description)) return;

            string query = "INSERT INTO SupportTickets (UserId, Subject, Description) VALUES (@Uid, @Sub, @Desc)";
            DatabaseHelper.ExecuteNonQuery(query, new SqlParameter[] {
                new SqlParameter("@Uid", userId),
                new SqlParameter("@Sub", subject),
                new SqlParameter("@Desc", description)
            });

            txtSubject.Text = "";
            txtDescription.Text = "";
            LoadMyTickets();
        }
    }
}
