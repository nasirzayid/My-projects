using System;
using System.Data;
using System.Web.UI;
using assignment_project.DAL;

namespace assignment_project
{
    public partial class PublicResources : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadPublicResources();
            }
        }

        private void LoadPublicResources()
        {
            string query = "SELECT * FROM Resources WHERE IsPublic = 1 ORDER BY UploadDate DESC";
            DataTable dt = DatabaseHelper.ExecuteQuery(query);
            rptPublicResources.DataSource = dt;
            rptPublicResources.DataBind();
        }
    }
}
