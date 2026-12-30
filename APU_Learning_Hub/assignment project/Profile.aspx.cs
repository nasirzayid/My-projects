using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using assignment_project.DAL;
using assignment_project.Security;

namespace assignment_project
{
    public partial class Profile : Page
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
                int profileId = Convert.ToInt32(Session["UserId"]);

                // If Admin is viewing another user
                if (Request.QueryString["uid"] != null && Session["Role"]?.ToString() == "Admin")
                {
                    profileId = Convert.ToInt32(Request.QueryString["uid"]);
                    btnUpdate.Visible = false;
                    btnChangePass.Visible = false;
                }

                LoadProfileData(profileId);
            }
        }

        private void LoadProfileData(int userId)
        {
            string query = "SELECT * FROM Users WHERE UserId = @Id";
            DataTable dt = DatabaseHelper.ExecuteQuery(query, new SqlParameter[] { new SqlParameter("@Id", userId) });

            if (dt.Rows.Count > 0)
            {
                DataRow row = dt.Rows[0];
                ltlFullName.Text = row["FullName"].ToString();
                txtFullName.Text = row["FullName"].ToString();
                txtEmail.Text = row["Email"].ToString();
                txtTPNumber.Text = row["TPNumber"].ToString();
                ltlTPNum.Text = row["TPNumber"].ToString();
                txtRole.Text = row["Role"].ToString();
                ltlMemberSince.Text = Convert.ToDateTime(row["CreatedAt"]).ToString("MMMM yyyy");

                // Dynamic Stats
                string role = row["Role"].ToString();
                
                // Stat 1: Sessions
                string sessionCountQuery = (role == "Tutor") ? 
                    "SELECT COUNT(*) FROM Bookings WHERE TutorId = @Id AND Status = 'Completed'" : 
                    "SELECT COUNT(*) FROM Bookings WHERE StudentId = @Id AND Status = 'Completed'";
                ltlStat1.Text = DatabaseHelper.ExecuteScalar(sessionCountQuery, new SqlParameter[] { new SqlParameter("@Id", userId) }).ToString();
                ltlStat1Label.Text = (role == "Tutor") ? "Sessions Hosted" : "Learning Sessions";

                // Stat 2: Messages
                string msgQuery = "SELECT COUNT(*) FROM Messages WHERE SenderId = @Id";
                ltlStat2.Text = DatabaseHelper.ExecuteScalar(msgQuery, new SqlParameter[] { new SqlParameter("@Id", userId) }).ToString();
                ltlStat2Label.Text = "Messages Sent";
            }
        }

        protected void btnUpdate_Click(object sender, EventArgs e)
        {
            int userId = Convert.ToInt32(Session["UserId"]);
            string fullName = txtFullName.Text.Trim();

            if (string.IsNullOrEmpty(fullName)) return;

            string query = "UPDATE Users SET FullName = @Name WHERE UserId = @Id";
            DatabaseHelper.ExecuteNonQuery(query, new SqlParameter[] {
                new SqlParameter("@Name", fullName),
                new SqlParameter("@Id", userId)
            });

            Session["FullName"] = fullName;
            lblMsg.Text = "Profile updated successfully!";
            lblMsg.ForeColor = System.Drawing.Color.Green;
            ltlFullName.Text = fullName;
        }

        protected void btnChangePass_Click(object sender, EventArgs e)
        {
            string newPass = txtNewPassword.Text;
            string confirm = txtConfirmPassword.Text;

            if (string.IsNullOrEmpty(newPass) || newPass != confirm)
            {
                lblMsg.Text = "Passwords do not match!";
                lblMsg.ForeColor = System.Drawing.Color.Red;
                return;
            }

            int userId = Convert.ToInt32(Session["UserId"]);
            string hash = PasswordHelper.HashPassword(newPass);

            string query = "UPDATE Users SET PasswordHash = @Hash WHERE UserId = @Id";
            DatabaseHelper.ExecuteNonQuery(query, new SqlParameter[] {
                new SqlParameter("@Hash", hash),
                new SqlParameter("@Id", userId)
            });

            lblMsg.Text = "Password changed successfully!";
            lblMsg.ForeColor = System.Drawing.Color.Green;
            txtNewPassword.Text = "";
            txtConfirmPassword.Text = "";
        }
    }
}
