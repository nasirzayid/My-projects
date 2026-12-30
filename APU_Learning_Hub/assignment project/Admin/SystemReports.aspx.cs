using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using assignment_project.DAL;

namespace assignment_project.Admin
{
    public partial class SystemReports : Page
    {

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null || Session["Role"]?.ToString() != "Admin")
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadSummaryStats();
                LoadPopularResources();
                LoadBookingBreakdown();
                LoadTutorPerformance();
                LoadRegistrationTrends();
            }
        }

        private void LoadSummaryStats()
        {
            // Total Users Breakdown
            DataTable dtUsers = DatabaseHelper.ExecuteQuery("SELECT Role, IsApproved, COUNT(*) as Count FROM Users GROUP BY Role, IsApproved");
            int total = 0;
            int students = 0;
            int tutors = 0;

            foreach (DataRow row in dtUsers.Rows)
            {
                int count = Convert.ToInt32(row["Count"]);
                total += count;
                string role = row["Role"].ToString();
                bool approved = Convert.ToBoolean(row["IsApproved"]);

                if (role == "Student") students += count;
                else if (role == "Tutor" && approved) tutors += count;
            }

            ltlTotalUsers.Text = total.ToString();
            ltlStudents.Text = students.ToString();
            ltlTutors.Text = tutors.ToString();

            // Total Resources
            ltlTotalResources.Text = DatabaseHelper.ExecuteScalar("SELECT COUNT(*) FROM Resources").ToString();

            // Total Bookings
            ltlTotalBookings.Text = DatabaseHelper.ExecuteScalar("SELECT COUNT(*) FROM Bookings").ToString();

            // Total Engagement (Views)
            ltlTotalViews.Text = DatabaseHelper.ExecuteScalar("SELECT COUNT(*) FROM ResourceAccesses").ToString();
        }

        private void LoadPopularResources()
        {
            string query = @"
                SELECT TOP 5 r.Title, r.Category, r.ModuleCode, COUNT(a.AccessId) as ViewCount
                FROM Resources r
                LEFT JOIN ResourceAccesses a ON r.ResourceId = a.ResourceId
                GROUP BY r.ResourceId, r.Title, r.Category, r.ModuleCode
                ORDER BY ViewCount DESC";
            
            gvPopularResources.DataSource = DatabaseHelper.ExecuteQuery(query);
            gvPopularResources.DataBind();
        }

        private void LoadBookingBreakdown()
        {
            string query = "SELECT Status, COUNT(*) as Count FROM Bookings GROUP BY Status";
            rptBookingStatus.DataSource = DatabaseHelper.ExecuteQuery(query);
            rptBookingStatus.DataBind();
        }

        private void LoadTutorPerformance()
        {
            string query = @"
                SELECT u.FullName, 
                       (SELECT COUNT(*) FROM TutorAvailabilities ta WHERE ta.TutorId = u.UserId) as AvailabilityCount,
                       (SELECT COUNT(*) FROM Bookings b WHERE b.TutorId = u.UserId) as BookingCount
                FROM Users u
                WHERE u.Role = 'Tutor' AND u.IsApproved = 1";
            
            gvTutorPerformance.DataSource = DatabaseHelper.ExecuteQuery(query);
            gvTutorPerformance.DataBind();
        }

        private void LoadRegistrationTrends()
        {
            string query = @"
                SELECT FORMAT(CreatedAt, 'yyyy-MM') as Month, COUNT(*) as RegCount
                FROM Users
                GROUP BY FORMAT(CreatedAt, 'yyyy-MM')
                ORDER BY Month DESC";
            gvRegistrationTrends.DataSource = DatabaseHelper.ExecuteQuery(query);
            gvRegistrationTrends.DataBind();
        }

        // Helper Methods for UI
        public string GetProgressBarClass(string status)
        {
            switch (status)
            {
                case "Approved": return "bg-success";
                case "Pending": return "bg-warning";
                case "Cancelled": return "bg-danger";
                case "Completed": return "bg-info";
                default: return "bg-secondary";
            }
        }

        public string GetPercentage(object count)
        {
            int total = Convert.ToInt32(DatabaseHelper.ExecuteScalar("SELECT COUNT(*) FROM Bookings"));
            if (total == 0) return "0";
            double val = Convert.ToDouble(count);
            return ((val / total) * 100).ToString("0");
        }

        public string GetEfficiency(object bookingCount, object availabilityCount)
        {
            double bc = Convert.ToDouble(bookingCount);
            double ac = Convert.ToDouble(availabilityCount);
            if (ac == 0) return "0";
            return ((bc / ac) * 100).ToString("0");
        }
    }
}
