using System;
using System.Web.UI;
using assignment_project.BLL;

namespace assignment_project.Tutor
{
    public partial class Certification : Page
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
                LoadCertificationData();
            }
        }

        private void LoadCertificationData()
        {
            int tutorId = Convert.ToInt32(Session["UserId"]);
            double completedHours = BookingManager.GetTutorCompletedHours(tutorId);

            lblHoursCompleted.Text = completedHours.ToString("N1");

            int targetHours = 10;
            int percentage = (int)Math.Min((completedHours / (double)targetHours) * 100, 100);
            
            pnlProgressBar.Style.Add("width", percentage + "%");
            pnlProgressBar.Controls.Add(new LiteralControl(percentage + "%"));

            if (completedHours >= targetHours)
            {
                pnlNotEligible.Visible = false;
                pnlEligible.Visible = true;
            }
        }

        protected void btnDownloadCert_Click(object sender, EventArgs e)
        {
            Response.Redirect("Certificate.aspx");
        }
    }
}
