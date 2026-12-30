using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
using assignment_project.BLL;

namespace assignment_project.Student
{
    public partial class MyBookings : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null || Session["Role"].ToString() != "Student")
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadBookings();
            }
        }

        private void LoadBookings()
        {
            int studentId = Convert.ToInt32(Session["UserId"]);
            DataTable dt = BookingManager.GetStudentBookings(studentId);
            gvBookings.DataSource = dt;
            gvBookings.DataBind();
        }

        protected void gvBookings_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            // Custom logic for row styling if needed
        }
    }
}
