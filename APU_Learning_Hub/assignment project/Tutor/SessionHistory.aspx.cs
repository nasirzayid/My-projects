using System;
using System.Web.UI;
using System.Web.UI.WebControls;
using assignment_project.BLL;

namespace assignment_project.Tutor
{
    public partial class SessionHistory : Page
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
                LoadHistory();
            }
        }

        private void LoadHistory()
        {
            int tutorId = Convert.ToInt32(Session["UserId"]);
            gvHistory.DataSource = BookingManager.GetTutorSessionHistory(tutorId);
            gvHistory.DataBind();
        }

        protected void gvHistory_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "Complete")
            {
                int bookingId = Convert.ToInt32(e.CommandArgument);
                int tutorId = Convert.ToInt32(Session["UserId"]);
                if (BookingManager.UpdateBookingStatus(bookingId, "Completed", tutorId))
                {
                    LoadHistory();
                }
            }
        }
    }
}
