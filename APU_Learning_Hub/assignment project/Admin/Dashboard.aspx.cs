using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using assignment_project.DAL;

namespace assignment_project.Admin
{
    public partial class Dashboard : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null || Session["Role"].ToString() != "Admin")
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadStats();
                LoadPendingTutors();
            }
        }

        private void LoadStats()
        {
            lblTotalStudents.Text = DatabaseHelper.ExecuteScalar("SELECT COUNT(*) FROM Users WHERE Role = 'Student'").ToString();
            lblTotalTutors.Text = DatabaseHelper.ExecuteScalar("SELECT COUNT(*) FROM Users WHERE Role = 'Tutor' AND IsApproved = 1").ToString();
            lblTotalBookings.Text = DatabaseHelper.ExecuteScalar("SELECT COUNT(*) FROM Bookings").ToString();
            lblTotalResources.Text = DatabaseHelper.ExecuteScalar("SELECT COUNT(*) FROM Resources").ToString();
        }

        private void LoadPendingTutors()
        {
            string query = "SELECT * FROM Users WHERE Role = 'Tutor' AND IsApproved = 0 ORDER BY CreatedAt DESC";
            gvPendingTutors.DataSource = DatabaseHelper.ExecuteQuery(query);
            gvPendingTutors.DataBind();
        }

        protected void gvPendingTutors_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "Approve")
            {
                int userId = Convert.ToInt32(e.CommandArgument);
                string query = "UPDATE Users SET IsApproved = 1 WHERE UserId = @UserId";
                if (DatabaseHelper.ExecuteNonQuery(query, new SqlParameter[] { new SqlParameter("@UserId", userId) }) > 0)
                {
                    ScriptManager.RegisterStartupScript(this, GetType(), "alert", "alert('Tutor approved successfully!');", true);
                    LoadStats();
                    LoadPendingTutors();
                }
            }
        }
    }
}
