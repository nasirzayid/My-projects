using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using assignment_project.DAL;
using assignment_project.BLL;

namespace assignment_project.Tutor
{
    public partial class Dashboard : Page
    {

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null || Session["Role"].ToString() != "Tutor")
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
            int tutorId = Convert.ToInt32(Session["UserId"]);

            // Stats
            double completedHours = BookingManager.GetTutorCompletedHours(tutorId);
            lblCompletedHours.Text = completedHours.ToString("N1");
            
            // Certification Tracking
            if (completedHours >= 20) {
                lblCertificationStatus.Text = "Senior Tutor";
                lblCertificationStatus.CssClass = "badge badge-success";
                lnkViewCertificate.Visible = true;
                lblCertIneligible.Visible = false;
            } else if (completedHours >= 5) {
                lblCertificationStatus.Text = "Certified Tutor";
                lblCertificationStatus.CssClass = "badge badge-info";
                lnkViewCertificate.Visible = true;
                lblCertIneligible.Visible = false;
            } else {
                lblCertificationStatus.Text = "Trainee";
                lblCertificationStatus.CssClass = "badge badge-secondary";
                lnkViewCertificate.Visible = false;
                lblCertIneligible.Visible = true;
            }

            string upcomingQuery = "SELECT COUNT(*) FROM Bookings WHERE TutorId = @TutorId AND Status = 'Accepted' AND BookingDate >= CAST(GETDATE() AS DATE)";
            lblUpcomingSessions.Text = DatabaseHelper.ExecuteScalar(upcomingQuery, new SqlParameter[] {
                new SqlParameter("@TutorId", tutorId)
            }).ToString();

            // Pending Bookings
            DataTable pendingDt = BookingManager.GetTutorPendingBookings(tutorId);
            lblPendingRequests.Text = pendingDt.Rows.Count.ToString();
            rptPendingBookings.DataSource = pendingDt;
            rptPendingBookings.DataBind();

            // Upcoming Accepted Bookings
            DataTable acceptedDt = BookingManager.GetTutorAcceptedBookings(tutorId);
            lblUpcomingSessions.Text = acceptedDt.Rows.Count.ToString();
            rptUpcomingSessions.DataSource = acceptedDt;
            rptUpcomingSessions.DataBind();
        }

        protected void rptPendingBookings_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int bookingId = Convert.ToInt32(e.CommandArgument);
            int tutorId = Convert.ToInt32(Session["UserId"]);
            string status = e.CommandName == "Accept" ? "Accepted" : "Rejected";

            if (BookingManager.UpdateBookingStatus(bookingId, status, tutorId))
            {
                ScriptManager.RegisterStartupScript(this, GetType(), "alert", $"alert('The request has been {status.ToLower()} successfully!');", true);
                LoadDashboardData();
            }
            else
            {
                ScriptManager.RegisterStartupScript(this, GetType(), "alert", "alert('Action failed. Please try again.');", true);
            }
        }
    }
}
