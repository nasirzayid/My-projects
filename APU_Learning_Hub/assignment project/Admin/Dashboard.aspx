<%@ Page Title="Admin Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="Dashboard.aspx.cs" Inherits="assignment_project.Admin.Dashboard" %>

    <asp:Content ID="HeadContent" ContentPlaceHolderID="HeadContent" runat="server">
        <style>
            .admin-stat-card {
                border-radius: 20px;
                padding: 25px;
                margin-bottom: 20px;
            }

            .stat-val {
                font-size: 2.8rem;
                font-weight: 800;
                margin-bottom: 0;
            }

            .stat-label {
                font-size: 1rem;
                font-weight: 600;
                text-transform: uppercase;
                letter-spacing: 1px;
            }
            .text-students { color: #007bff; }
            .text-tutors { color: #28a745; }
            .text-bookings { color: #fd7e14; }
            .text-resources { color: #17a2b8; }
        </style>
    </asp:Content>

    <asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="row mb-4">
            <div class="col-md-12">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <h2><i class="fas fa-shield-alt"></i> Administrative Control Center</h2>
                        <p class="lead text-muted">Platform overview and management.</p>
                    </div>
                    <a href="../Logout.aspx" class="btn btn-outline-danger btn-sm">
                        <i class="fas fa-sign-out-alt"></i> Logout Session
                    </a>
                </div>
            </div>
        </div>

        <!-- Platform Stats -->
        <div class="row">
            <div class="col-md-3">
                <div class="admin-stat-card glass-card hover-lift text-center">
                    <div class="stat-val text-students">
                        <asp:Label ID="lblTotalStudents" runat="server">0</asp:Label>
                    </div>
                    <div class="stat-label text-muted">Total Students</div>
                    <i class="fas fa-user-graduate fa-2x mt-3 text-students opacity-25"></i>
                </div>
            </div>
            <div class="col-md-3">
                <div class="admin-stat-card glass-card hover-lift text-center">
                    <div class="stat-val text-tutors">
                        <asp:Label ID="lblTotalTutors" runat="server">0</asp:Label>
                    </div>
                    <div class="stat-label text-muted">Total Tutors</div>
                    <i class="fas fa-chalkboard-teacher fa-2x mt-3 text-tutors opacity-25"></i>
                </div>
            </div>
            <div class="col-md-3">
                <div class="admin-stat-card glass-card hover-lift text-center">
                    <div class="stat-val text-bookings">
                        <asp:Label ID="lblTotalBookings" runat="server">0</asp:Label>
                    </div>
                    <div class="stat-label text-muted">Total Bookings</div>
                    <i class="fas fa-calendar-check fa-2x mt-3 text-bookings opacity-25"></i>
                </div>
            </div>
            <div class="col-md-3">
                <div class="admin-stat-card glass-card hover-lift text-center">
                    <div class="stat-val text-resources">
                        <asp:Label ID="lblTotalResources" runat="server">0</asp:Label>
                    </div>
                    <div class="stat-label text-muted">Resources Shared</div>
                    <i class="fas fa-file-alt fa-2x mt-3 text-resources opacity-25"></i>
                </div>
            </div>
        </div>

        <div class="row mt-4">
            <!-- New Tutor Approvals -->
            <div class="col-lg-8">
                <div class="dashboard-card glass-card hover-lift">
                    <h3 class="mb-4"><i class="fas fa-user-check text-success"></i> Pending Tutor Approvals</h3>
                    <asp:GridView ID="gvPendingTutors" runat="server" AutoGenerateColumns="False"
                        CssClass="table table-hover border-0" DataKeyNames="UserId" OnRowCommand="gvPendingTutors_RowCommand">
                        <Columns>
                            <asp:BoundField DataField="FullName" HeaderText="Name" />
                            <asp:BoundField DataField="Email" HeaderText="Email" />
                            <asp:BoundField DataField="TPNumber" HeaderText="TP Number" />
                            <asp:TemplateField HeaderText="Actions">
                                <ItemTemplate>
                                    <asp:LinkButton ID="btnApprove" runat="server" CommandName="Approve"
                                        CommandArgument='<%# Eval("UserId") %>' CssClass="btn btn-sm btn-success px-4 rounded-pill">
                                        <i class="fas fa-check"></i> Approve
                                    </asp:LinkButton>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                        <EmptyDataTemplate>
                            <div class="text-center py-4">
                                <p class="text-muted">No tutors pending approval.</p>
                            </div>
                        </EmptyDataTemplate>
                    </asp:GridView>
                </div>
            </div>

            <!-- System Actions -->
            <div class="col-lg-4">
                <div class="dashboard-card glass-card hover-lift h-100">
                    <h3 class="mb-4"><i class="fas fa-cogs"></i> Admin Utils</h3>
                    <div class="list-group list-group-flush bg-transparent">
                        <a href="~/Admin/UserManagement.aspx" runat="server" class="list-group-item list-group-item-action bg-transparent border-0 px-0">
                            <i class="fas fa-users text-primary mr-2"></i> User Management
                        </a>
                        <a href="~/Admin/ResourceMonitor.aspx" runat="server" class="list-group-item list-group-item-action bg-transparent border-0 px-0">
                            <i class="fas fa-file-contract text-success mr-2"></i> Monitor Resources
                        </a>
                        <a href="~/Admin/SystemReports.aspx" runat="server" class="list-group-item list-group-item-action bg-transparent border-0 px-0">
                            <i class="fas fa-chart-pie text-info mr-2"></i> Platform Reports
                        </a>
                        <a href="~/Admin/SupportDesk.aspx" runat="server" class="list-group-item list-group-item-action bg-transparent border-0 px-0">
                            <i class="fas fa-headset text-danger mr-2"></i> Support Desk
                        </a>
                        <a href="~/Messages.aspx" runat="server" class="list-group-item list-group-item-action bg-transparent border-0 px-0">
                            <i class="fas fa-envelope text-warning mr-2"></i> Messages
                        </a>
                        <a href="~/Profile.aspx" runat="server" class="list-group-item list-group-item-action bg-transparent border-0 px-0">
                            <i class="fas fa-user-cog text-secondary mr-2"></i> My Profile
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </asp:Content>