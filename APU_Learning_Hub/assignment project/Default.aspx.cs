using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace assignment_project
{
    public partial class _Default : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] != null && Session["Role"] != null)
            {
                string role = Session["Role"].ToString();
                switch (role)
                {
                    case "Student": Response.Redirect("~/Student/Dashboard.aspx"); break;
                    case "Tutor": Response.Redirect("~/Tutor/Dashboard.aspx"); break;
                    case "Admin": Response.Redirect("~/Admin/Dashboard.aspx"); break;
                }
            }
        }
    }
}