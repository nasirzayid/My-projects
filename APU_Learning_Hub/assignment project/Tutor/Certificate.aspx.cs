using System;
using System.Data;
using System.Web.UI;
using assignment_project.BLL;

namespace assignment_project.Tutor
{
    public partial class Certificate : Page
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
                LoadCertificateData();
            }
        }

        private void LoadCertificateData()
        {
            int tutorId = Convert.ToInt32(Session["UserId"]);
            string tutorName = Session["FullName"].ToString();

            // Use existing BLL to get completed hours
            double hours = BookingManager.GetTutorCompletedHours(tutorId);

            if (hours < 5)
            {
                // Ineligible tutors redirected back
                Response.Redirect("Dashboard.aspx?msg=ineligible");
                return;
            }

            ltlTutorName.Text = tutorName;
            ltlHours.Text = Math.Floor(hours).ToString();
            ltlDate.Text = DateTime.Now.ToString("MMMM dd, yyyy");

            // Logic for tiers
            if (hours >= 50)
            {
                ltlTierName.Text = "Master Tutor";
                divTier.Attributes["class"] = "tier-badge badge-gold";
            }
            else if (hours >= 20)
            {
                ltlTierName.Text = "Senior Tutor";
                divTier.Attributes["class"] = "tier-badge badge-silver";
            }
            else
            {
                ltlTierName.Text = "Certified Tutor";
                divTier.Attributes["class"] = "tier-badge badge-bronze";
            }
        }
    }
}
