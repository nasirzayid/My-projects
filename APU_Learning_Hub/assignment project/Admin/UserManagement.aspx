<%@ Page Title="User Management" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="UserManagement.aspx.cs" Inherits="assignment_project.Admin.UserManagement" %>

    <asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">

        <div class="row mb-4">
            <div class="col-md-12">
                <a href="Dashboard.aspx" class="btn btn-outline-secondary mb-3">
                    <i class="fas fa-arrow-left"></i> Back to Dashboard
                </a>
                <h2><i class="fas fa-users-cog"></i> User Management</h2>
                <p class="text-muted">Manage all student and tutor accounts on the platform.</p>
            </div>
        </div>

        <%-- Status message shown after actions --%>
            <asp:Label ID="lblStatus" runat="server" CssClass="alert alert-success" Visible="false"
                EnableViewState="false" />

            <div class="row mb-4">
                <div class="col-md-4">
                    <div class="input-group">
                        <asp:TextBox ID="txtSearchUser" runat="server" CssClass="form-control"
                            placeholder="Search by name or email..."></asp:TextBox>
                        <div class="input-group-append">
                            <asp:Button ID="btnSearchUser" runat="server" Text="Search" CssClass="btn btn-primary"
                                OnClick="btnSearchUser_Click" />
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <asp:DropDownList ID="ddlRoleFilter" runat="server" CssClass="form-control" AutoPostBack="true"
                        OnSelectedIndexChanged="RoleFilter_Changed">
                        <asp:ListItem Text="All Roles" Value=""></asp:ListItem>
                        <asp:ListItem Text="Student" Value="Student"></asp:ListItem>
                        <asp:ListItem Text="Tutor" Value="Tutor"></asp:ListItem>
                        <asp:ListItem Text="Admin" Value="Admin"></asp:ListItem>
                    </asp:DropDownList>
                </div>
            </div>

            <div class="row">
                <div class="col-md-12">
                    <div class="dashboard-card">
                        <table class="table table-hover">
                            <thead>
                                <tr>
                                    <th>TP Number</th>
                                    <th>Full Name</th>
                                    <th>Email</th>
                                    <th>Role</th>
                                    <th>Approved</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater ID="rptUsers" runat="server">
                                    <ItemTemplate>
                                        <tr>
                                            <td>
                                                <%# Eval("TPNumber") %>
                                            </td>
                                            <td>
                                                <%# Eval("FullName") %>
                                            </td>
                                            <td>
                                                <%# Eval("Email") %>
                                            </td>
                                            <td>
                                                <span class="badge badge-info">
                                                    <%# Eval("Role") %>
                                                </span>
                                            </td>
                                            <td>
                                                <%# Convert.ToBoolean(Eval("IsApproved"))
                                                    ? "<span class='badge badge-success'>Approved</span>"
                                                    : "<span class='badge badge-warning'>Pending</span>" %>
                                            </td>
                                            <td>
                                                <asp:LinkButton ID="btnToggle" runat="server" CommandName="Toggle"
                                                    CommandArgument='<%# Eval("UserId") %>'
                                                    OnCommand="btnToggle_Command"
                                                    CssClass="btn btn-sm btn-outline-info" title="Toggle Approval">
                                                    <i class="fas fa-toggle-on"></i>
                                                </asp:LinkButton>
                                                <asp:LinkButton ID="btnReset" runat="server" CommandName="Reset"
                                                    CommandArgument='<%# Eval("UserId") %>'
                                                    OnCommand="btnReset_Command"
                                                    CssClass="btn btn-sm btn-outline-warning" title="Reset Password"
                                                    OnClientClick="return confirm('Reset password to default (123456)?');">
                                                    <i class="fas fa-key"></i>
                                                </asp:LinkButton>
                                                <a href='<%# "../Profile.aspx?uid=" + Eval("UserId") %>' class="btn btn-sm btn-outline-primary" title="View Profile"><i class="fas fa-user text-primary"></i></a>
                                                &nbsp;
                                                <asp:LinkButton ID="btnDelete" runat="server" CommandName="Delete"
                                                    CommandArgument='<%# Eval("UserId") %>'
                                                    OnCommand="btnDelete_Command"
                                                    CssClass="btn btn-sm btn-outline-danger" title="Delete User"
                                                    OnClientClick="return confirm('WARNING: This will delete ALL user data. Proceed?');">
                                                    <i class="fas fa-trash"></i>
                                                </asp:LinkButton>
                                            </td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                                <asp:Label ID="lblNoUsers" runat="server" Visible="false">
                                    <tr>
                                        <td colspan="6" class="text-center text-muted py-4">No users found.</td>
                                    </tr>
                                </asp:Label>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

    </asp:Content>