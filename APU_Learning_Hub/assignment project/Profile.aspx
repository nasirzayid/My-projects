<%@ Page Title="My Profile" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Profile.aspx.cs" Inherits="assignment_project.Profile" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="row mb-3">
        <div class="col-md-12">
            <a href='<%: Session["Role"].ToString() == "Admin" ? "Admin/Dashboard.aspx" : (Session["Role"].ToString() == "Tutor" ? "Tutor/Dashboard.aspx" : "Student/Dashboard.aspx") %>' 
               class="btn btn-outline-secondary">
                <i class="fas fa-arrow-left"></i> Back to Dashboard
            </a>
        </div>
    </div>
    <div class="row justify-content-center">
        <div class="col-md-4">
            <div class="card glass-card hover-lift text-center mb-4">
                <div class="card-body">
                    <div class="position-relative d-inline-block mb-3">
                        <img src="https://ui-avatars.com/api/?name=<%: Session["FullName"] %>&size=120&background=0066cc&color=fff" 
                             class="rounded-circle shadow" alt="Avatar" />
                        <span class="badge badge-primary position-absolute" style="bottom: 5px; right: 5px;"><%: Session["Role"] %></span>
                    </div>
                    <h3 class="mb-1"><asp:Literal ID="ltlFullName" runat="server" /></h3>
                    <p class="text-muted small">ID: <asp:Literal ID="ltlTPNum" runat="server" /></p>
                    <div class="badge badge-soft-info px-3 py-2">Member since <asp:Literal ID="ltlMemberSince" runat="server" /></div>
                    
                    <div class="row mt-4 pt-3 border-top">
                        <div class="col-6">
                            <h4 class="mb-0 text-primary"><asp:Literal ID="ltlStat1" runat="server">0</asp:Literal></h4>
                            <span class="text-muted small"><asp:Literal ID="ltlStat1Label" runat="server">Sessions</asp:Literal></span>
                        </div>
                        <div class="col-6">
                            <h4 class="mb-0 text-success"><asp:Literal ID="ltlStat2" runat="server">0</asp:Literal></h4>
                            <span class="text-muted small"><asp:Literal ID="ltlStat2Label" runat="server">Messages</asp:Literal></span>
                        </div>
                    </div>
                </div>
            </div>

            <div class="card glass-card hover-lift mb-4">
                <div class="card-body">
                    <h5 class="card-title"><i class="fas fa-lock text-muted mr-2"></i> Security</h5>
                    <p class="small text-muted mb-3">Update your password to keep your account secure.</p>
                    <div class="form-group">
                        <asp:TextBox ID="txtNewPassword" runat="server" TextMode="Password" placeholder="New Password" CssClass="form-control mb-2"></asp:TextBox>
                        <asp:TextBox ID="txtConfirmPassword" runat="server" TextMode="Password" placeholder="Confirm Password" CssClass="form-control mb-3"></asp:TextBox>
                    </div>
                    <asp:Button ID="btnChangePass" runat="server" Text="Update Password" CssClass="btn btn-outline-primary btn-block" OnClick="btnChangePass_Click" />
                </div>
            </div>
        </div>

        <div class="col-md-6">
            <div class="card glass-card hover-lift border-0 mb-4 h-100">
                <div class="card-body p-4">
                    <h4 class="mb-4"><i class="fas fa-user-edit text-primary mr-2"></i> Account Details</h4>
                    
                    <div class="row mb-3">
                        <div class="col-md-12">
                            <div class="form-group">
                                <label class="text-muted small font-weight-bold">Display Name</label>
                                <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control form-control-lg"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                    <div class="row mb-3">
                        <div class="col-md-12">
                            <div class="form-group">
                                <label class="text-muted small font-weight-bold">Email Address</label>
                                <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" ReadOnly="true" style="background: rgba(0,0,0,0.03);"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                    <div class="row mb-3">
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="text-muted small font-weight-bold">Official ID (TP)</label>
                                <asp:TextBox ID="txtTPNumber" runat="server" CssClass="form-control" ReadOnly="true" style="background: rgba(0,0,0,0.03);"></asp:TextBox>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="text-muted small font-weight-bold">Account Role</label>
                                <asp:TextBox ID="txtRole" runat="server" CssClass="form-control" ReadOnly="true" style="background: rgba(0,0,0,0.03);"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                    <div class="mt-4 pt-3 border-top">
                        <asp:Button ID="btnUpdate" runat="server" Text="Save General Changes" CssClass="btn btn-primary btn-lg px-5 shadow" OnClick="btnUpdate_Click" />
                        <asp:Label ID="lblMsg" runat="server" CssClass="ml-3 font-weight-bold d-block mt-2"></asp:Label>
                    </div>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
