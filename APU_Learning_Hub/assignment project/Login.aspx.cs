using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Security.Cryptography;
using System.Text;
using assignment_project.Security;

namespace assignment_project
{
    public partial class Login : Page
    {
        private string connectionString = System.Configuration.ConfigurationManager.ConnectionStrings["APUConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Clear any existing session
                Session.Clear();
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            if (Page.IsValid)
            {
                string email = txtEmail.Text.Trim();
                string password = txtPassword.Text;

                // Verify credentials
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"SELECT UserId, FullName, Email, Role, IsApproved, PasswordHash 
                                   FROM Users 
                                   WHERE (Email = @Email OR TPNumber = @Email)";
                    
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@Email", email);
                        
                        conn.Open();
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                string storedHash = reader["PasswordHash"].ToString();
                                
                                if (PasswordHelper.VerifyPassword(password, storedHash))
                                {
                                    string role = reader["Role"].ToString();
                                    bool isApproved = Convert.ToBoolean(reader["IsApproved"]);

                                    // Check tutor approval
                                    if (role == "Tutor" && !isApproved)
                                    {
                                        lblError.Text = "Your tutor account is pending admin approval.";
                                        lblError.Visible = true;
                                        return;
                                    }

                                    // Set session variables
                                    Session["UserId"] = reader["UserId"].ToString();
                                    Session["FullName"] = reader["FullName"].ToString();
                                    Session["Email"] = reader["Email"].ToString();
                                    Session["Role"] = role;

                                    // Redirect based on role
                                    switch (role)
                                    {
                                        case "Student":
                                            Response.Redirect("~/Student/Dashboard.aspx");
                                            break;
                                        case "Tutor":
                                            Response.Redirect("~/Tutor/Dashboard.aspx");
                                            break;
                                        case "Admin":
                                            Response.Redirect("~/Admin/Dashboard.aspx");
                                            break;
                                        default:
                                            Response.Redirect("~/Default.aspx");
                                            break;
                                    }
                                }
                                else
                                {
                                    lblError.Text = "Invalid email or password.";
                                    lblError.Visible = true;
                                }
                            }
                            else
                            {
                                lblError.Text = "Invalid email or password.";
                                lblError.Visible = true;
                            }
                        }
                    }
                }
            }
        }
    }
}
