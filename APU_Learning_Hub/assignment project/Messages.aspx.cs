using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using assignment_project.DAL;

namespace assignment_project
{
    public partial class Messages : Page
    {
        protected global::System.Web.UI.WebControls.PlaceHolder phNoUsers;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null)
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                if (!VerifyUserExists()) return;
                LoadUsers();
                if (Request.QueryString["to"] != null)
                {
                    LoadChat(Convert.ToInt32(Request.QueryString["to"]));
                }
            }
        }

        private void LoadUsers()
        {
            string query = "SELECT UserId, FullName, Role FROM Users WHERE IsApproved = 1 AND UserId <> @MyId";
            DataTable dt = DatabaseHelper.ExecuteQuery(query, new SqlParameter[] { new SqlParameter("@MyId", Session["UserId"]) });
            rptUsers.DataSource = dt;
            rptUsers.DataBind();
            
            phNoUsers.Visible = (dt.Rows.Count == 0);
        }

        private void LoadChat(int otherId)
        {
            int myId = Convert.ToInt32(Session["UserId"]);
            
            // Get user info
            string userQuery = "SELECT FullName FROM Users WHERE UserId = @Id";
            DataTable userDt = DatabaseHelper.ExecuteQuery(userQuery, new SqlParameter[] { new SqlParameter("@Id", otherId) });
            if (userDt.Rows.Count > 0)
            {
                ltlChatWith.Text = userDt.Rows[0]["FullName"].ToString();
                pnlChat.Visible = true;
                pnlNoChat.Visible = false;

                // Load messages
                string msgQuery = @"SELECT * FROM Messages 
                                  WHERE (SenderId = @MyId AND ReceiverId = @OtherId) 
                                  OR (SenderId = @OtherId AND ReceiverId = @MyId) 
                                  ORDER BY SentAt";
                
                rptMessages.DataSource = DatabaseHelper.ExecuteQuery(msgQuery, new SqlParameter[] {
                    new SqlParameter("@MyId", myId),
                    new SqlParameter("@OtherId", otherId)
                });
                rptMessages.DataBind();

                // Mark as read
                string markRead = "UPDATE Messages SET IsRead = 1 WHERE SenderId = @OtherId AND ReceiverId = @MyId";
                DatabaseHelper.ExecuteNonQuery(markRead, new SqlParameter[] {
                    new SqlParameter("@OtherId", otherId),
                    new SqlParameter("@MyId", myId)
                });
            }
        }

        private bool VerifyUserExists()
        {
            int myId = Convert.ToInt32(Session["UserId"]);
            object result = DatabaseHelper.ExecuteScalar("SELECT COUNT(*) FROM Users WHERE UserId = @Id", new SqlParameter[] { new SqlParameter("@Id", myId) });
            if (Convert.ToInt32(result) == 0)
            {
                Session.Clear();
                Response.Redirect("~/Login.aspx?error=session_expired");
                return false;
            }
            return true;
        }

        protected void btnSend_Click(object sender, EventArgs e)
        {
            if (Request.QueryString["to"] == null || string.IsNullOrWhiteSpace(txtMessage.Text)) return;
            if (!VerifyUserExists()) return;

            try
            {
                int myId = Convert.ToInt32(Session["UserId"]);
                int otherId = Convert.ToInt32(Request.QueryString["to"]);
                string text = txtMessage.Text.Trim();

                string query = "INSERT INTO Messages (SenderId, ReceiverId, MessageText) VALUES (@Sid, @Rid, @Text)";
                DatabaseHelper.ExecuteNonQuery(query, new SqlParameter[] {
                    new SqlParameter("@Sid", myId),
                    new SqlParameter("@Rid", otherId),
                    new SqlParameter("@Text", text)
                });

                txtMessage.Text = "";
                LoadChat(otherId);
            }
            catch (Exception ex)
            {
                // Log or show localized error info
                System.Diagnostics.Debug.WriteLine("Message Send Error: " + ex.Message);
            }
        }
    }
}
