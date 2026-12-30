<%@ Page Title="Tutor Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="Dashboard.aspx.cs" Inherits="assignment_project.Tutor.Dashboard" %>

    <asp:Content ID="HeadContent" ContentPlaceHolderID="HeadContent" runat="server">
        <style>
            .dashboard-card {
                border-radius: 20px;
                padding: 25px;
                margin-bottom: 20px;
                transition: all 0.3s ease;
            }

            .stat-number {
                font-size: 2.5rem;
                font-weight: bold;
                color: #0066CC;
            }

            .request-card {
                border-left: 5px solid #ffc107;
                padding: 15px;
                margin-bottom: 10px;
                border-radius: 12px;
                transition: all 0.2s ease;
            }
            .request-card:hover { transform: translateX(5px); background: rgba(255, 193, 7, 0.05); }

            .upcoming-card {
                border-left: 5px solid #28a745;
                padding: 20px;
                margin-bottom: 15px;
                border-radius: 12px;
                transition: all 0.2s ease;
            }
            .upcoming-card:hover { transform: translateX(5px); background: rgba(40, 167, 69, 0.05); }
        </style>
    </asp:Content>

    <asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="row mb-4">
            <div class="col-md-12">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <h2>Welcome, Tutor <%: Session["FullName"] %>!</h2>
                        <p class="lead text-muted">Manage your tutoring schedule and requests here.</p>
                    </div>
                    <a href="../Logout.aspx" class="btn btn-outline-danger btn-sm">
                        <i class="fas fa-sign-out-alt"></i> Logout Session
                    </a>
                </div>
            </div>
        </div>

        <div class="row">
            <div class="col-md-3">
                <div class="dashboard-card glass-card hover-lift text-center">
                    <i class="fas fa-clock fa-3x text-primary mb-3"></i>
                    <div class="stat-number">
                        <asp:Label ID="lblPendingRequests" runat="server">0</asp:Label>
                    </div>
                    <h5 class="text-muted">Pending Requests</h5>
                </div>
            </div>
            <div class="col-md-3">
                <div class="dashboard-card glass-card hover-lift text-center">
                    <i class="fas fa-history fa-3x text-success mb-3"></i>
                    <div class="stat-number">
                        <asp:Label ID="lblCompletedHours" runat="server">0</asp:Label>
                    </div>
                    <h5 class="text-muted">Hours Completed</h5>
                </div>
            </div>
            <div class="col-md-3">
                <div class="dashboard-card glass-card hover-lift text-center" style="min-height: 220px;">
                    <i class="fas fa-certificate fa-3x text-warning mb-3"></i>
                    <div class="stat-number" style="font-size: 1rem; margin-top: 5px;">
                        <asp:Label ID="lblCertificationStatus" runat="server" CssClass="badge-premium">Calculating...</asp:Label>
                    </div>
                    <div class="mt-3">
                        <asp:HyperLink ID="lnkViewCertificate" runat="server" NavigateUrl="Certificate.aspx" 
                            CssClass="btn btn-sm btn-warning btn-block font-weight-bold" Visible="false">
                            <i class="fas fa-award"></i> View Certificate
                        </asp:HyperLink>
                        <asp:Label ID="lblCertIneligible" runat="server" CssClass="text-muted small d-block mt-2">
                            (Requires 5+ hours)
                        </asp:Label>
                    </div>
                    <h5 class="text-muted mt-2">Rank</h5>
                </div>
            </div>
            <div class="col-md-3">
                <div class="dashboard-card glass-card hover-lift text-center">
                    <i class="fas fa-calendar-alt fa-3x text-warning mb-3"></i>
                    <div class="stat-number">
                        <asp:Label ID="lblUpcomingSessions" runat="server">0</asp:Label>
                    </div>
                    <h5 class="text-muted">Confirmed</h5>
                </div>
            </div>
        </div>

        <div class="row">
            <!-- Upcoming Sessions -->
            <div class="col-lg-8">
                <div class="dashboard-card border-success">
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <h3 class="text-success"><i class="fas fa-video"></i> My Upcoming Sessions</h3>
                        <span class="badge badge-success">Confirmed</span>
                    </div>

                    <asp:Repeater ID="rptUpcomingSessions" runat="server">
                        <ItemTemplate>
                            <div class="upcoming-card glass-card">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <h5 class="mb-1 text-success"><%# Eval("Subject") %></h5>
                                        <p class="mb-0 text-muted">
                                            <i class="fas fa-user-graduate"></i> <%# Eval("StudentName") %> |
                                            <i class="fas fa-calendar"></i> <%# Convert.ToDateTime(Eval("BookingDate")).ToString("MMM dd, yyyy") %> |
                                            <i class="fas fa-clock"></i> <%# Eval("StartTime") %>
                                        </p>
                                    </div>
                                    <div class="d-flex align-items-center">
                                        <asp:HyperLink ID="lnkJoin" runat="server" 
                                            NavigateUrl='<%# "MeetingRoom.aspx?id=" + Eval("BookingId") %>' 
                                            CssClass="btn btn-sm btn-success px-4">
                                            <i class="fas fa-play"></i> Join
                                        </asp:HyperLink>
                                    </div>
                                </div>
                            </div>
                        </ItemTemplate>
                        <FooterTemplate>
                            <asp:Panel ID="pnlNoUpcoming" runat="server" Visible='<%# rptUpcomingSessions.Items.Count == 0 %>'>
                                <div class="text-center py-4">
                                    <p class="text-muted">No scheduled sessions for today.</p>
                                </div>
                            </asp:Panel>
                        </FooterTemplate>
                    </asp:Repeater>
                </div>

                <!-- New Requests -->
                <div class="dashboard-card">
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <h3><i class="fas fa-bell text-warning"></i> New Booking Requests</h3>
                        <a href="BookingRequests.aspx" class="btn btn-outline-primary btn-sm">Manage</a>
                    </div>

                    <asp:Repeater ID="rptPendingBookings" runat="server" OnItemCommand="rptPendingBookings_ItemCommand">
                        <ItemTemplate>
                            <div class="request-card glass-card">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <h5 class="mb-1"><%# Eval("Subject") %></h5>
                                        <p class="mb-0 text-muted">
                                            <i class="fas fa-user"></i> <%# Eval("StudentName") %> |
                                            <i class="fas fa-calendar"></i> <%# Convert.ToDateTime(Eval("BookingDate")).ToString("MMM dd, yyyy") %>
                                        </p>
                                    </div>
                                    <div class="d-flex align-items-center" style="gap:5px;">
                                        <asp:LinkButton ID="btnAccept" runat="server" CommandName="Accept" 
                                            CommandArgument='<%# Eval("BookingId") %>' CssClass="btn btn-sm btn-success">
                                            <i class="fas fa-check"></i>
                                        </asp:LinkButton>
                                        <asp:LinkButton ID="btnReject" runat="server" CommandName="Reject" 
                                            CommandArgument='<%# Eval("BookingId") %>' CssClass="btn btn-sm btn-outline-danger">
                                            <i class="fas fa-times"></i>
                                        </asp:LinkButton>
                                        <a href="BookingRequests.aspx" class="btn btn-sm btn-light" title="View Details">
                                            <i class="fas fa-eye"></i>
                                        </a>
                                    </div>
                                </div>
                            </div>
                        </ItemTemplate>
                        <FooterTemplate>
                            <asp:Panel ID="pnlNoRequests" runat="server" Visible='<%# rptPendingBookings.Items.Count == 0 %>'>
                                <div class="text-center py-4">
                                    <p class="text-muted">All caught up!</p>
                                </div>
                            </asp:Panel>
                        </FooterTemplate>
                    </asp:Repeater>
                </div>
            </div>

            <!-- Quick Actions -->
            <div class="col-lg-4">
                <div class="dashboard-card">
                    <h3 class="mb-4"><i class="fas fa-tools"></i> Tutor Actions</h3>
                    <div class="list-group">
                        <a href="MeetingRoom.aspx" class="list-group-item list-group-item-action">
                            <i class="fas fa-video text-danger"></i> Start Live Session
                        </a>
                        <a href="Availability.aspx" class="list-group-item list-group-item-action">
                            <i class="fas fa-calendar-alt text-primary"></i> Update My Availability
                        </a>
                        <a href="BookingRequests.aspx" class="list-group-item list-group-item-action">
                            <i class="fas fa-tasks text-success"></i> Manage Bookings
                        </a>
                        <a href="SessionHistory.aspx" class="list-group-item list-group-item-action">
                            <i class="fas fa-history text-info"></i> View Session History
                        </a>
                        <a href="Support.aspx" class="list-group-item list-group-item-action">
                            <i class="fas fa-headset text-warning"></i> Tutor Support
                        </a>
                        <a href="../Messages.aspx" class="list-group-item list-group-item-action">
                            <i class="fas fa-envelope text-primary"></i> Messages
                        </a>
                        <a href="../Profile.aspx" class="list-group-item list-group-item-action">
                            <i class="fas fa-user text-secondary"></i> My Profile
                        </a>
                        <a href="Certification.aspx" class="list-group-item list-group-item-action">
                            <i class="fas fa-certificate text-warning"></i> My Certification
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </asp:Content>