using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using assignment_project.DAL;

namespace assignment_project.Tutor
{
    public partial class Availability : Page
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
                BindGrid();
            }
        }

        private void BindGrid()
        {
            int tutorId = Convert.ToInt32(Session["UserId"]);
            string query = "SELECT * FROM TutorAvailabilities WHERE TutorId = @TutorId ORDER BY DayOfWeek, StartTime";
            DataTable dt = DatabaseHelper.ExecuteQuery(query, new SqlParameter[] {
                new SqlParameter("@TutorId", tutorId)
            });
            gvAvailability.DataSource = dt;
            gvAvailability.DataBind();
        }

        protected string GetDayName(int day)
        {
            return ((DayOfWeek)day).ToString();
        }

        protected void btnAdd_Click(object sender, EventArgs e)
        {
            int tutorId = Convert.ToInt32(Session["UserId"]);
            int day = Convert.ToInt32(ddlDay.SelectedValue);
            TimeSpan start = TimeSpan.Parse(txtStart.Text);
            TimeSpan end = TimeSpan.Parse(txtEnd.Text);

            string query = "INSERT INTO TutorAvailabilities (TutorId, DayOfWeek, StartTime, EndTime, IsActive) VALUES (@TutorId, @Day, @Start, @End, 1)";
            SqlParameter[] parameters = new SqlParameter[] {
                new SqlParameter("@TutorId", tutorId),
                new SqlParameter("@Day", day),
                new SqlParameter("@Start", start),
                new SqlParameter("@End", end)
            };

            if (DatabaseHelper.ExecuteNonQuery(query, parameters) > 0)
            {
                lblAddStatus.Text = "Slot added successfully!";
                lblAddStatus.CssClass = "text-success";
                BindGrid();
            }
            else
            {
                lblAddStatus.Text = "Failed to add slot.";
                lblAddStatus.CssClass = "text-danger";
            }
        }

        protected void gvAvailability_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int id = (int)gvAvailability.DataKeys[e.RowIndex].Value;
            string query = "DELETE FROM TutorAvailabilities WHERE AvailabilityId = @Id";
            DatabaseHelper.ExecuteNonQuery(query, new SqlParameter[] {
                new SqlParameter("@Id", id)
            });
            BindGrid();
        }
    }
}
