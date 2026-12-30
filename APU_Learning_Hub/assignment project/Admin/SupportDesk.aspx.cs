using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using assignment_project.DAL;

namespace assignment_project.Admin
{
    public partial class SupportDesk : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null || Session["Role"]?.ToString() != "Admin")
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadTickets();
            }
        }

        private void LoadTickets()
        {
            string query = @"SELECT t.*, u.FullName 
                           FROM SupportTickets t 
                           INNER JOIN Users u ON t.UserId = u.UserId";
            
            DataTable allTickets = DatabaseHelper.ExecuteQuery(query);
            
            DataView openView = new DataView(allTickets);
            openView.RowFilter = "Status = 'Open'";
            gvOpenTickets.DataSource = openView;
            gvOpenTickets.DataBind();

            DataView resolvedView = new DataView(allTickets);
            resolvedView.RowFilter = "Status = 'Resolved'";
            gvResolvedTickets.DataSource = resolvedView;
            gvResolvedTickets.DataBind();
        }

        protected void gvTickets_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "ViewTicket")
            {
                int ticketId = Convert.ToInt32(e.CommandArgument);
                ShowTicketDetail(ticketId);
            }
        }

        private void ShowTicketDetail(int id)
        {
            string query = "SELECT t.*, u.FullName FROM SupportTickets t INNER JOIN Users u ON t.UserId = u.UserId WHERE TicketId = @Id";
            DataTable dt = DatabaseHelper.ExecuteQuery(query, new SqlParameter[] { new SqlParameter("@Id", id) });
            
            if (dt.Rows.Count > 0)
            {
                DataRow row = dt.Rows[0];
                lblTicketId.Text = row["TicketId"].ToString();
                lblTicketSubject.Text = row["Subject"].ToString();
                ltlDescription.Text = row["Description"].ToString().Replace("\n", "<br>");
                txtAdminReply.Text = row["AdminReply"].ToString();
                
                ViewState["SelectedTicketId"] = id;
                pnlTicketDetail.Visible = true;

                btnResolve.Visible = row["Status"].ToString() == "Open";
            }
        }

        protected void btnClose_Click(object sender, EventArgs e)
        {
            pnlTicketDetail.Visible = false;
        }

        protected void btnUpdate_Click(object sender, EventArgs e)
        {
            SaveTicket(false);
        }

        protected void btnResolve_Click(object sender, EventArgs e)
        {
            SaveTicket(true);
        }

        private void SaveTicket(bool resolve)
        {
            if (ViewState["SelectedTicketId"] == null) return;

            int id = (int)ViewState["SelectedTicketId"];
            string reply = txtAdminReply.Text.Trim();
            string status = resolve ? "Resolved" : "Open";

            string query = "UPDATE SupportTickets SET AdminReply = @Reply, Status = @Status, UpdatedAt = GETDATE() WHERE TicketId = @Id";
            DatabaseHelper.ExecuteNonQuery(query, new SqlParameter[] {
                new SqlParameter("@Reply", reply),
                new SqlParameter("@Status", status),
                new SqlParameter("@Id", id)
            });

            pnlTicketDetail.Visible = false;
            LoadTickets();
        }
    }
}
