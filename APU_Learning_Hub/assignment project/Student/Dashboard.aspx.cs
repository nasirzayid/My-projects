using System;
using System.Data;
using System.Web.UI;
using assignment_project.DAL;

namespace assignment_project.Student
{
    public partial class Dashboard : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Security check
            if (Session["UserId"] == null || Session["Role"] == null || Session["Role"].ToString() != "Student")
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadDashboardData();
            }
        }

        private void LoadDashboardData()
        {
            int userId = Convert.ToInt32(Session["UserId"]);

            // Get resources accessed count
            try
            {
                string resourcesQuery = "SELECT COUNT(*) FROM ResourceAccesses WHERE StudentId = @UserId";
                lblResources.Text = DatabaseHelper.ExecuteScalar(resourcesQuery,
                    new System.Data.SqlClient.SqlParameter[] {
                        new System.Data.SqlClient.SqlParameter("@UserId", userId)
                    }).ToString();
            }
            catch { lblResources.Text = "0"; }

            // Get upcoming sessions
            try
            {
                string sessionsQuery = @"SELECT b.*, u.FullName as TutorName 
                                       FROM Bookings b 
                                       INNER JOIN Users u ON b.TutorId = u.UserId 
                                       WHERE b.StudentId = @UserId 
                                       AND b.Status IN ('Pending', 'Accepted')
                                       ORDER BY b.BookingDate, b.StartTime";

                DataTable sessions = DatabaseHelper.ExecuteQuery(sessionsQuery,
                    new System.Data.SqlClient.SqlParameter[] {
                        new System.Data.SqlClient.SqlParameter("@UserId", userId)
                    });

                lblSessions.Text = sessions.Rows.Count.ToString();
                rptSessions.DataSource = sessions;
                rptSessions.DataBind();
            }
            catch
            {
                lblSessions.Text = "0";
            }

            // Get quiz count
            try
            {
                string quizQuery = "SELECT COUNT(*) FROM QuizResults WHERE StudentId = @UserId";
                lblQuizzes.Text = DatabaseHelper.ExecuteScalar(quizQuery,
                    new System.Data.SqlClient.SqlParameter[] {
                        new System.Data.SqlClient.SqlParameter("@UserId", userId)
                    }).ToString();
            }
            catch { lblQuizzes.Text = "0"; }
        }
    }
}
