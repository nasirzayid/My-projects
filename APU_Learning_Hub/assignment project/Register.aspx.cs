using System;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using assignment_project.Security;

namespace assignment_project
{
    public partial class Register : Page
    {
        private string connectionString = System.Configuration.ConfigurationManager.ConnectionStrings["APUConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected void ddlRole_SelectedIndexChanged(object sender, EventArgs e)
        {
            pnlStudentInfo.Visible = (ddlRole.SelectedValue == "Student");
        }

        protected void cvTP_ServerValidate(object source, ServerValidateEventArgs args)
        {
            string tpNumber = args.Value;
            System.Text.RegularExpressions.Regex regex = new System.Text.RegularExpressions.Regex(@"^TP\d{6}$");
            args.IsValid = regex.IsMatch(tpNumber);
        }

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            if (Page.IsValid)
            {
                string fullName = txtFullName.Text.Trim();
                string tpNumber = txtTPNumber.Text.Trim();
                string email = txtEmail.Text.Trim();
                string password = txtPassword.Text;
                string role = ddlRole.SelectedValue;
                int intakeYear = 0;
                int.TryParse(txtIntakeYear.Text, out intakeYear);
                string program = txtProgram.Text.Trim();

                // Check for existing user
                if (UserExists(tpNumber, email))
                {
                    lblStatus.Text = "User with this TP Number or Email already exists.";
                    lblStatus.Visible = true;
                    return;
                }

                // Create user
                string hashedPassword = PasswordHelper.HashPassword(password);
                bool isApproved = (role == "Student"); // Tutors need admin approval

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"INSERT INTO Users 
                                   (FullName, TPNumber, Email, PasswordHash, Role, IntakeYear, Program, IsApproved) 
                                   VALUES (@FullName, @TPNumber, @Email, @Hash, @Role, @Year, @Program, @Approved)";
                    
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@FullName", fullName);
                        cmd.Parameters.AddWithValue("@TPNumber", tpNumber);
                        cmd.Parameters.AddWithValue("@Email", email);
                        cmd.Parameters.AddWithValue("@Hash", hashedPassword);
                        cmd.Parameters.AddWithValue("@Role", role);
                        cmd.Parameters.AddWithValue("@Year", intakeYear == 0 ? (object)DBNull.Value : intakeYear);
                        cmd.Parameters.AddWithValue("@Program", string.IsNullOrEmpty(program) ? (object)DBNull.Value : program);
                        cmd.Parameters.AddWithValue("@Approved", isApproved);

                        conn.Open();
                        if (cmd.ExecuteNonQuery() > 0)
                        {
                            if (role == "Tutor")
                            {
                                ScriptManager.RegisterStartupScript(this, GetType(), "alert", "alert('Registration successful! Your account is pending admin approval.'); window.location='Login.aspx';", true);
                            }
                            else
                            {
                                ScriptManager.RegisterStartupScript(this, GetType(), "alert", "alert('Registration successful! You can now login.'); window.location='Login.aspx';", true);
                            }
                        }
                        else
                        {
                            lblStatus.Text = "Registration failed. Please try again.";
                            lblStatus.Visible = true;
                        }
                    }
                }
            }
        }

        private bool UserExists(string tpNumber, string email)
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string query = "SELECT COUNT(*) FROM Users WHERE TPNumber = @TP OR Email = @Email";
                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@TP", tpNumber);
                    cmd.Parameters.AddWithValue("@Email", email);
                    conn.Open();
                    return (int)cmd.ExecuteScalar() > 0;
                }
            }
        }
    }
}
