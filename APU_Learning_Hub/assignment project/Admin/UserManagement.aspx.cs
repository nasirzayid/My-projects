using System;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using assignment_project.DAL;

namespace assignment_project.Admin
{
    public partial class UserManagement : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null || Session["Role"] == null || Session["Role"].ToString() != "Admin")
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadUsers();
            }
        }

        private void LoadUsers()
        {
            string query = "SELECT UserId, TPNumber, FullName, Email, Role, IsApproved FROM Users WHERE 1=1";
            var parameters = new System.Collections.Generic.List<SqlParameter>();

            if (!string.IsNullOrEmpty(txtSearchUser.Text.Trim()))
            {
                query += " AND (FullName LIKE @Search OR Email LIKE @Search OR TPNumber LIKE @Search)";
                parameters.Add(new SqlParameter("@Search", "%" + txtSearchUser.Text.Trim() + "%"));
            }

            if (!string.IsNullOrEmpty(ddlRoleFilter.SelectedValue))
            {
                query += " AND Role = @Role";
                parameters.Add(new SqlParameter("@Role", ddlRoleFilter.SelectedValue));
            }

            query += " ORDER BY Role, FullName";
            var dt = DatabaseHelper.ExecuteQuery(query, parameters.ToArray());
            rptUsers.DataSource = dt;
            rptUsers.DataBind();
            lblNoUsers.Visible = (dt.Rows.Count == 0);
        }

        protected void btnSearchUser_Click(object sender, EventArgs e)
        {
            LoadUsers();
        }

        protected void RoleFilter_Changed(object sender, EventArgs e)
        {
            LoadUsers();
        }

        // Called when "Toggle Approval" button is clicked
        protected void btnToggle_Command(object sender, CommandEventArgs e)
        {
            int userId = Convert.ToInt32(e.CommandArgument);
            string query = "UPDATE Users SET IsApproved = CASE WHEN IsApproved = 1 THEN 0 ELSE 1 END WHERE UserId = @UserId";
            int rows = DatabaseHelper.ExecuteNonQuery(query, new SqlParameter[] { new SqlParameter("@UserId", userId) });

            lblStatus.Text = rows > 0 ? "✔ User approval status updated successfully." : "⚠ Could not update user. Please try again.";
            lblStatus.CssClass = rows > 0 ? "alert alert-success d-block" : "alert alert-danger d-block";
            lblStatus.Visible = true;

            LoadUsers();
        }

        // Called when "Reset Password" button is clicked
        protected void btnReset_Command(object sender, CommandEventArgs e)
        {
            int userId = Convert.ToInt32(e.CommandArgument);
            // Default password is "123456"
            string defaultHash = assignment_project.Security.PasswordHelper.HashPassword("123456");
            
            string query = "UPDATE Users SET PasswordHash = @Hash WHERE UserId = @UserId";
            int rows = DatabaseHelper.ExecuteNonQuery(query, new SqlParameter[] { 
                new SqlParameter("@Hash", defaultHash),
                new SqlParameter("@UserId", userId) 
            });

            lblStatus.Text = rows > 0 ? "✔ Password reset to '123456' successfully." : "⚠ Could not reset password.";
            lblStatus.CssClass = rows > 0 ? "alert alert-success d-block" : "alert alert-danger d-block";
            lblStatus.Visible = true;
        }

        // Called when "Delete" button is clicked
        protected void btnDelete_Command(object sender, CommandEventArgs e)
        {
            int userId = Convert.ToInt32(e.CommandArgument);
            
            // Clean up dependencies before deleting user
            string[] cleanupQueries = new string[] {
                "DELETE FROM QuizResults WHERE StudentId = @UserId",
                "DELETE FROM QuizQuestions WHERE QuizId IN (SELECT QuizId FROM Quizzes WHERE CreatedBy = @UserId)",
                "DELETE FROM Quizzes WHERE CreatedBy = @UserId",
                "DELETE FROM StudentNotes WHERE StudentId = @UserId",
                "DELETE FROM Flashcards WHERE StudentId = @UserId",
                "DELETE FROM ResourceAccesses WHERE StudentId = @UserId",
                "DELETE FROM SupportTickets WHERE UserId = @UserId",
                "DELETE FROM StudentBookshelf WHERE StudentId = @UserId",
                "DELETE FROM Messages WHERE SenderId = @UserId OR ReceiverId = @UserId",
                "DELETE FROM Bookings WHERE StudentId = @UserId OR TutorId = @UserId",
                "DELETE FROM TutorAvailabilities WHERE TutorId = @UserId",
                "DELETE FROM Resources WHERE UploadedBy = @UserId",
                "DELETE FROM Users WHERE UserId = @UserId"
            };

            bool success = true;
            foreach (var q in cleanupQueries)
            {
                try {
                    DatabaseHelper.ExecuteNonQuery(q, new SqlParameter[] { new SqlParameter("@UserId", userId) });
                } catch { success = false; }
            }

            lblStatus.Text = success ? "✔ User and all associated data deleted successfully." : "⚠ Partial deletion occurred. Some records may remain due to constraints.";
            lblStatus.CssClass = success ? "alert alert-success d-block" : "alert alert-warning d-block";
            lblStatus.Visible = true;

            LoadUsers();
        }
    }
}
