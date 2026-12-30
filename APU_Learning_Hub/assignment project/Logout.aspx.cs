using System;
using System.Web;

namespace assignment_project
{
    public partial class Logout : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            
            // Clear authentication cookie if using FormsAuth
            if (HttpContext.Current.Request.Cookies[".ASPXAUTH"] != null)
            {
                HttpCookie authCookie = new HttpCookie(".ASPXAUTH", "");
                authCookie.Expires = DateTime.Now.AddDays(-1d);
                Response.Cookies.Add(authCookie);
            }

            Response.Redirect("~/Login.aspx");
        }
    }
}
