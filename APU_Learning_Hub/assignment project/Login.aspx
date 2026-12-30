<%@ Page Title="Login" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs"
    Inherits="assignment_project.Login" %>

    <asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
        <style>
            /* Override body and container for full width/height */
            body {
                margin: 0;
                padding: 0;
                font-family: 'Inter', system-ui, sans-serif;
            }

            .body-content {
                padding: 0 !important;
                max-width: 100% !important;
                margin-top: 0 !important;
            }

            .navbar-apu {
                display: none;
                /* Hide standard nav for this auth page */
            }

            footer.footer-apu {
                display: none;
                /* Hide footer */
            }

            .auth-container {
                min-height: 100vh;
                width: 100vw;
                background: linear-gradient(to bottom right, #0f172a, #1e3a8a, #1e293b);
                display: flex;
                align-items: center;
                justify-content: center;
                padding: 1rem;
                box-sizing: border-box;
                position: relative;
                z-index: 1000;
            }

            .auth-card {
                display: flex;
                flex-direction: column;
                width: 100%;
                max-width: 1200px;
                height: 80vh;
                min-height: 600px;
                background: white;
                border-radius: 1.5rem;
                box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.4);
                overflow: hidden;
            }

            @media (min-width: 768px) {
                .auth-card {
                    flex-direction: row;
                }

                .auth-left-panel {
                    display: block !important;
                }
            }

            .auth-left-panel {
                flex: 1;
                position: relative;
                display: none;
                /* Hidden on mobile */
                overflow: hidden;
            }

            .auth-left-panel img {
                width: 100%;
                height: 100%;
                object-fit: cover;
            }

            .back-btn {
                position: absolute;
                top: 1.5rem;
                left: 1.5rem;
                z-index: 10;
                width: 2.5rem;
                height: 2.5rem;
                background: rgba(0, 0, 0, 0.2);
                backdrop-filter: blur(4px);
                border-radius: 50%;
                display: flex;
                align-items: center;
                justify-content: center;
                color: white;
                text-decoration: none;
                transition: all 0.3s;
            }

            .back-btn:hover {
                background: rgba(0, 0, 0, 0.4);
                color: white;
            }

            .auth-right-panel {
                flex: 1;
                padding: 2rem;
                display: flex;
                flex-direction: column;
                justify-content: flex-start;
                overflow-y: auto;
            }

            @media (min-width: 768px) {
                .auth-right-panel {
                    padding: 3rem;
                }
            }

            .auth-header {
                margin-bottom: 2rem;
            }

            .auth-title {
                font-size: 1.875rem;
                font-weight: 700;
                color: #111827;
                margin-bottom: 0.5rem;
            }

            .auth-subtitle {
                color: #4b5563;
            }

            .auth-link {
                color: #2563eb;
                font-weight: 500;
                text-decoration: none;
            }

            .auth-link:hover {
                color: #1d4ed8;
                text-decoration: none;
            }

            .form-group {
                margin-bottom: 1.5rem;
            }

            .form-label {
                display: block;
                font-size: 0.875rem;
                font-weight: 500;
                color: #374151;
                margin-bottom: 0.5rem;
            }

            .form-control-custom {
                width: 100%;
                padding: 0.75rem 1rem;
                border: 1px solid #d1d5db;
                border-radius: 0.75rem;
                outline: none;
                transition: all 0.2s;
                box-sizing: border-box;
            }

            .form-control-custom:focus {
                border-color: #3b82f6;
                box-shadow: 0 0 0 2px rgba(59, 130, 246, 0.2);
            }

            .btn-submit {
                width: 100%;
                background-color: #000B18;
                /* APU Dark */
                color: white;
                padding: 0.75rem 1rem;
                border-radius: 0.75rem;
                font-weight: 500;
                border: none;
                cursor: pointer;
                transition: background-color 0.2s;
                margin-top: 1rem;
            }

            .btn-submit:hover {
                background-color: #1f2937;
            }

            .checkbox-wrapper {
                display: flex;
                align-items: center;
                gap: 0.75rem;
                margin-top: 1rem;
            }

            .checkbox-wrapper input[type="checkbox"] {
                width: 1rem;
                height: 1rem;
                accent-color: #2563eb;
            }

            .checkbox-wrapper label {
                font-size: 0.875rem;
                color: #4b5563;
            }

            .error-message {
                color: #dc2626;
                font-size: 0.875rem;
                margin-top: 0.25rem;
                display: block;
            }
        </style>

        <div class="auth-container">
            <div class="auth-card">

                <!-- Left Panel with Image -->
                <div class="auth-left-panel">
                    <a href="Default.aspx" class="back-btn"><i class="fas fa-arrow-left"></i></a>
                    <img src="https://www.apu.edu.my/sites/default/files/apu_campus_new_2.jpg" alt="APU Campus"
                        onerror="this.src='https://images.unsplash.com/photo-1541339907198-e08756dedf3f?w=1200&auto=format&fit=crop'" />
                </div>

                <!-- Right Panel with Form -->
                <div class="auth-right-panel">
                    <div class="auth-header">
                        <h1 class="auth-title">Welcome Back</h1>
                        <p class="auth-subtitle">
                            Don't have an account? <a href="Register.aspx" class="auth-link">Register here</a>
                        </p>
                    </div>

                    <asp:ValidationSummary ID="ValidationSummary1" runat="server" CssClass="alert alert-danger"
                        HeaderText="Please correct the following errors:" ShowMessageBox="false" ShowSummary="true" />

                    <div class="form-group">
                        <label class="form-label">Email or TP Number</label>
                        <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control-custom"
                            placeholder="email@apu.edu.my / TP000000"></asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail"
                            ErrorMessage="Email/TP is required" CssClass="error-message" Display="Dynamic">
                        </asp:RequiredFieldValidator>
                    </div>

                    <div class="form-group">
                        <div style="display:flex; justify-content: space-between; align-items: center;">
                            <label class="form-label mb-0">Password</label>
                            <a href="javascript:alert('Demo Mode: Your password is the same as your role name followed by 123! (e.g., Student123!). For real accounts, please contact support@apu.edu.my')" class="auth-link" style="font-size: 0.875rem;">Forgot password?</a>
                        </div>
                        <div style="position: relative;">
                            <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" CssClass="form-control-custom"
                                style="margin-top: 0.5rem; padding-right: 40px;" placeholder="********"></asp:TextBox>
                            <i id="togglePassword" class="fas fa-eye" style="position: absolute; right: 15px; top: 18px; cursor: pointer; color: #666;" onclick="togglePassVisibility()"></i>
                        </div>
                        <asp:RequiredFieldValidator ID="rfvPassword" runat="server" ControlToValidate="txtPassword"
                            ErrorMessage="Password is required" CssClass="error-message" Display="Dynamic">
                        </asp:RequiredFieldValidator>
                    </div>

                    <div class="checkbox-wrapper">
                        <asp:CheckBox ID="chkRemember" runat="server" />
                        <label>Keep me logged in</label>
                    </div>

                    <asp:Button ID="btnLogin" runat="server" Text="Log in" CssClass="btn-submit"
                        OnClick="btnLogin_Click" />

                    <asp:Label ID="lblError" runat="server" CssClass="error-message" Visible="false"
                        style="margin-top: 1rem; text-align: center;"></asp:Label>

                    <div style="margin-top: 2rem; border-top: 1px solid #eee; padding-top: 1.5rem;">
                        <p class="text-muted small text-center mb-3">Quick Role Access (Demo)</p>
                        <div style="display: flex; gap: 10px; justify-content: center;">
                            <button type="button" onclick="fillCreds('admin@apu.edu.my', 'Admin123!')" class="btn btn-sm btn-outline-secondary">Admin</button>
                            <button type="button" onclick="fillCreds('student@apu.edu.my', 'Student123!')" class="btn btn-sm btn-outline-secondary">Student</button>
                            <button type="button" onclick="fillCreds('tutor@apu.edu.my', 'Tutor123!')" class="btn btn-sm btn-outline-secondary">Tutor</button>
                        </div>
                        <p class="text-muted x-small text-center mt-2">Note: Ensure accounts exist with these passwords if testing.</p>
                    </div>
                </div>
            </div>
        </div>
        <script>
            function fillCreds(email, pass) {
                document.getElementById('<%= txtEmail.ClientID %>').value = email;
                document.getElementById('<%= txtPassword.ClientID %>').value = pass;
                // Auto-click login for demo ease
                document.getElementById('<%= btnLogin.ClientID %>').click();
            }

            function togglePassVisibility() {
                const passField = document.getElementById('<%= txtPassword.ClientID %>');
                const icon = document.getElementById('togglePassword');
                if (passField.type === "password") {
                    passField.type = "text";
                    icon.classList.remove('fa-eye');
                    icon.classList.add('fa-eye-slash');
                } else {
                    passField.type = "password";
                    icon.classList.remove('fa-eye-slash');
                    icon.classList.add('fa-eye');
                }
            }
        </script>
    </asp:Content>