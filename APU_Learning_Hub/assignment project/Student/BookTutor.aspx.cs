using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using assignment_project.DAL;
using assignment_project.BLL;

namespace assignment_project.Student
{
    public partial class BookTutor : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null || Session["Role"] == null || Session["Role"].ToString() != "Student")
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadTutors();
            }
        }

        private void LoadTutors()
        {
            string query = "SELECT UserId, FullName FROM Users WHERE Role = 'Tutor' AND IsApproved = 1 ORDER BY FullName";
            DataTable dt = DatabaseHelper.ExecuteQuery(query);
            ddlTutors.DataSource = dt;
            ddlTutors.DataTextField = "FullName";
            ddlTutors.DataValueField = "UserId";
            ddlTutors.DataBind();
            ddlTutors.Items.Insert(0, new ListItem("-- Select a Tutor --", ""));
        }

        protected void ddlTutors_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (!string.IsNullOrEmpty(ddlTutors.SelectedValue))
            {
                int tutorId = Convert.ToInt32(ddlTutors.SelectedValue);
                LoadTutorDetails(tutorId);
                pnlTutorInfo.Visible = true;
            }
            else
            {
                pnlTutorInfo.Visible = false;
            }
        }

        private void LoadTutorDetails(int tutorId)
        {
            string userQuery = "SELECT FullName, Program FROM Users WHERE UserId = @TutorId";
            DataTable userDt = DatabaseHelper.ExecuteQuery(userQuery, new SqlParameter[] {
                new SqlParameter("@TutorId", tutorId)
            });

            if (userDt.Rows.Count > 0)
            {
                lblTutorName.Text = userDt.Rows[0]["FullName"].ToString();
                lblTutorProgram.Text = userDt.Rows[0]["Program"].ToString();
            }

            string availQuery = "SELECT * FROM TutorAvailabilities WHERE TutorId = @TutorId AND IsActive = 1";
            DataTable availDt = DatabaseHelper.ExecuteQuery(availQuery, new SqlParameter[] {
                new SqlParameter("@TutorId", tutorId)
            });
            gvAvailability.DataSource = availDt;
            gvAvailability.DataBind();
        }

        protected string GetDayName(int day)
        {
            return ((DayOfWeek)day).ToString();
        }

        protected void btnBook_Click(object sender, EventArgs e)
        {
            if (Page.IsValid)
            {
                if (string.IsNullOrEmpty(ddlTutors.SelectedValue))
                {
                    lblBookingStatus.Text = "Please select a tutor first.";
                    lblBookingStatus.CssClass = "text-danger";
                    lblBookingStatus.Visible = true;
                    return;
                }

                int studentId = Convert.ToInt32(Session["UserId"]);
                int tutorId = Convert.ToInt32(ddlTutors.SelectedValue);
                string subject = txtSubject.Text.Trim();
                DateTime date = DateTime.Parse(txtDate.Text);
                TimeSpan startTime = TimeSpan.Parse(txtStartTime.Text);
                TimeSpan endTime = TimeSpan.Parse(txtEndTime.Text);
                string notes = txtNotes.Text.Trim();

                if (BookingManager.CreateBooking(studentId, tutorId, subject, date, startTime, endTime, notes))
                {
                    ScriptManager.RegisterStartupScript(this, GetType(), "alert", "alert('Booking request sent successfully!'); window.location='MyBookings.aspx';", true);
                }
                else
                {
                    lblBookingStatus.Text = "Failed to send booking request. Please try again.";
                    lblBookingStatus.CssClass = "text-danger";
                    lblBookingStatus.Visible = true;
                }
            }
        }
    }
}
