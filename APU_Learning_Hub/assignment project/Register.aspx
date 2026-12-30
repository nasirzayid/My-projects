<%@ Page Title="Register" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="Register.aspx.cs" Inherits="assignment_project.Register" %>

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
                height: 90vh;
                /* Taller for registration */
                min-height: 700px;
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
                /* Allow scrolling since form is long */
            }

            @media (min-width: 768px) {
                .auth-right-panel {
                    padding: 3rem;
                }
            }

            .auth-header {
                margin-bottom: 2rem;
                flex-shrink: 0;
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

            .form-section {
                margin-bottom: 1.5rem;
            }

            .form-section-title {
                font-size: 1.1rem;
                font-weight: 600;
                color: #1e3a8a;
                margin-bottom: 1rem;
                border-bottom: 1px solid #e5e7eb;
                padding-bottom: 0.5rem;
            }

            .form-group {
                margin-bottom: 1rem;
            }

            .form-group.half-width {
                width: 48%;
                display: inline-block;
                vertical-align: top;
            }

            .form-group.spacing-right {
                margin-right: 4%;
            }

            @media (max-width: 640px) {
                .form-group.half-width {
                    width: 100%;
                    display: block;
                    margin-right: 0;
                }
            }

            .form-label {
                display: block;
                font-size: 0.875rem;
                font-weight: 500;
                color: #374151;
                margin-bottom: 0.5rem;
            }

            .form-control-custom,
            select.form-control-custom {
                width: 100%;
                padding: 0.75rem 1rem;
                border: 1px solid #d1d5db;
                border-radius: 0.75rem;
                outline: none;
                transition: all 0.2s;
                box-sizing: border-box;
                background-color: white;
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

            .error-message {
                color: #dc2626;
                font-size: 0.8rem;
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
                        <h1 class="auth-title">Create an Account</h1>
                        <p class="auth-subtitle">
                            Already have an account? <a href="Login.aspx" class="auth-link">Log in</a>
                        </p>
                    </div>

                    <asp:ValidationSummary ID="vsRegister" runat="server" CssClass="alert alert-danger"
                        HeaderText="Please correct the following errors:" DisplayMode="BulletList" />

                    <!-- Personal Information -->
                    <div class="form-section">
                        <h4 class="form-section-title">Personal Information</h4>

                        <div class="form-group">
                            <label class="form-label">Full Name</label>
                            <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control-custom"
                                placeholder="John Doe"></asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfvFullName" runat="server" ControlToValidate="txtFullName"
                                ErrorMessage="Full name is required" CssClass="error-message" Display="Dynamic">
                            </asp:RequiredFieldValidator>
                        </div>

                        <div>
                            <div class="form-group half-width spacing-right">
                                <label class="form-label">TP Number</label>
                                <asp:TextBox ID="txtTPNumber" runat="server" CssClass="form-control-custom"
                                    placeholder="TP000000"></asp:TextBox>
                                <asp:RequiredFieldValidator ID="rfvTP" runat="server" ControlToValidate="txtTPNumber"
                                    ErrorMessage="TP Number is required" CssClass="error-message" Display="Dynamic">
                                </asp:RequiredFieldValidator>
                                <asp:CustomValidator ID="cvTP" runat="server" ControlToValidate="txtTPNumber"
                                    ErrorMessage="Invalid TP format" CssClass="error-message" Display="Dynamic"
                                    OnServerValidate="cvTP_ServerValidate"></asp:CustomValidator>
                            </div>
                            <div class="form-group half-width">
                                <label class="form-label">Email Address</label>
                                <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control-custom"
                                    placeholder="email@apu.edu.my"></asp:TextBox>
                                <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail"
                                    ErrorMessage="Email is required" CssClass="error-message" Display="Dynamic">
                                </asp:RequiredFieldValidator>
                                <asp:RegularExpressionValidator ID="revEmail" runat="server"
                                    ControlToValidate="txtEmail"
                                    ValidationExpression="\w+([-+.']\w+)*@\w+([-.]\w+)*\.\w+([-.]\w+)*"
                                    ErrorMessage="Invalid email format" CssClass="error-message" Display="Dynamic">
                                </asp:RegularExpressionValidator>
                            </div>
                        </div>
                    </div>

                    <!-- Role & Academic -->
                    <div class="form-section">
                        <h4 class="form-section-title">Account Role</h4>
                        <div class="form-group">
                            <label class="form-label">I am a...</label>
                            <asp:DropDownList ID="ddlRole" runat="server" CssClass="form-control-custom"
                                AutoPostBack="true" OnSelectedIndexChanged="ddlRole_SelectedIndexChanged">
                                <asp:ListItem Text="-- Select Role --" Value=""></asp:ListItem>
                                <asp:ListItem Text="Student" Value="Student"></asp:ListItem>
                                <asp:ListItem Text="Tutor" Value="Tutor"></asp:ListItem>
                            </asp:DropDownList>
                            <asp:RequiredFieldValidator ID="rfvRole" runat="server" ControlToValidate="ddlRole"
                                InitialValue="" ErrorMessage="Please select a role" CssClass="error-message"
                                Display="Dynamic"></asp:RequiredFieldValidator>
                        </div>

                        <asp:Panel ID="pnlStudentInfo" runat="server" Visible="false">
                            <div>
                                <div class="form-group half-width spacing-right">
                                    <label class="form-label">Intake Year</label>
                                    <asp:TextBox ID="txtIntakeYear" runat="server" CssClass="form-control-custom"
                                        TextMode="Number"></asp:TextBox>
                                    <asp:RangeValidator ID="rvYear" runat="server" ControlToValidate="txtIntakeYear"
                                        MinimumValue="2020" MaximumValue="2030" Type="Integer"
                                        ErrorMessage="Invalid year" CssClass="error-message" Display="Dynamic">
                                    </asp:RangeValidator>
                                </div>
                                <div class="form-group half-width">
                                    <label class="form-label">Program</label>
                                    <asp:TextBox ID="txtProgram" runat="server" CssClass="form-control-custom"
                                        placeholder="e.g. BSc CS"></asp:TextBox>
                                </div>
                            </div>
                        </asp:Panel>
                    </div>

                    <!-- Security -->
                    <div class="form-section">
                        <h4 class="form-section-title">Security</h4>
                        <div>
                            <div class="form-group half-width spacing-right">
                                <label class="form-label">Password</label>
                                <asp:TextBox ID="txtPassword" runat="server" TextMode="Password"
                                    CssClass="form-control-custom" placeholder="********"></asp:TextBox>
                                <asp:RequiredFieldValidator ID="rfvPass" runat="server" ControlToValidate="txtPassword"
                                    ErrorMessage="Password is required" CssClass="error-message" Display="Dynamic">
                                </asp:RequiredFieldValidator>
                            </div>
                            <div class="form-group half-width">
                                <label class="form-label">Confirm Password</label>
                                <asp:TextBox ID="txtConfirmPassword" runat="server" TextMode="Password"
                                    CssClass="form-control-custom" placeholder="********"></asp:TextBox>
                                <asp:CompareValidator ID="cvPass" runat="server" ControlToCompare="txtPassword"
                                    ControlToValidate="txtConfirmPassword" ErrorMessage="Passwords do not match"
                                    CssClass="error-message" Display="Dynamic"></asp:CompareValidator>
                            </div>
                        </div>
                    </div>

                    <asp:Button ID="btnRegister" runat="server" Text="Create Account" CssClass="btn-submit"
                        OnClick="btnRegister_Click" />

                    <asp:Label ID="lblStatus" runat="server" CssClass="error-message" Visible="false"
                        style="margin-top:1rem; text-align:center;"></asp:Label>
                </div>
            </div>
        </div>
    </asp:Content>