using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
using assignment_project.BLL;

namespace assignment_project.Tutor
{
    public partial class BookingRequests : Page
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
                LoadRequests();
            }
        }

        private void LoadRequests()
        {
            int tutorId = Convert.ToInt32(Session["UserId"]);
            DataTable dt = BookingManager.GetTutorPendingBookings(tutorId);
            gvRequests.DataSource = dt;
            gvRequests.DataBind();
        }

        protected void gvRequests_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int bookingId = Convert.ToInt32(e.CommandArgument);
            int tutorId = Convert.ToInt32(Session["UserId"]);
            string status = "";

            if (e.CommandName == "Accept")
            {
                status = "Accepted";
            }
            else if (e.CommandName == "Reject")
            {
                status = "Rejected";
            }

            if (!string.IsNullOrEmpty(status))
            {
                try
                {
                    if (BookingManager.UpdateBookingStatus(bookingId, status, tutorId))
                    {
                        ScriptManager.RegisterStartupScript(this, GetType(), "alert", $"alert('The request has been {status.ToLower()} successfully!');", true);
                        LoadRequests();
                    }
                    else
                    {
                        ScriptManager.RegisterStartupScript(this, GetType(), "alert", "alert('Could not update the booking status. Please try again.');", true);
                    }
                }
                catch (Exception ex)
                {
                    ScriptManager.RegisterStartupScript(this, GetType(), "alert", $"alert('An error occurred: {ex.Message}');", true);
                }
            }
        }
    }
}
