<%@ Page Title="Student Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="Dashboard.aspx.cs" Inherits="assignment_project.Student.Dashboard" %>

    <asp:Content ID="HeadContent" ContentPlaceHolderID="HeadContent" runat="server">
        <style>
            .dashboard-card {
                border-radius: 20px;
                padding: 25px;
                margin-bottom: 20px;
                animation: fadeInUp 0.6s ease-out;
            }

            @keyframes fadeInUp {
                from {
                    opacity: 0;
                    transform: translateY(20px);
                }

                to {
                    opacity: 1;
                    transform: translateY(0);
                }
            }

            .stat-number {
                font-size: 2.5rem;
                font-weight: bold;
                color: #0066CC;
            }

            .session-card {
                border-left: 5px solid #28a745;
                padding: 20px;
                margin-bottom: 15px;
                border-radius: 12px;
                transition: all 0.2s ease;
            }
            .session-card:hover {
                background: rgba(40, 167, 69, 0.05);
                transform: translateX(5px);
            }

            .status-pending {
                color: #856404;
                background: #fff3cd;
                padding: 4px 12px;
                border-radius: 12px;
            }

            .status-accepted {
                color: #155724;
                background: #d4edda;
                padding: 4px 12px;
                border-radius: 12px;
            }

            .status-completed {
                color: #004085;
                background: #cce5ff;
                padding: 4px 12px;
                border-radius: 12px;
            }
        </style>
    </asp:Content>

    <asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="row mb-4">
            <div class="col-md-12">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <h2 class="animate__animated animate__fadeInLeft">
                            Welcome back, <%: Session["FullName"] %>! &#128075;
                        </h2>
                        <p class="lead text-muted">Here's your learning journey at a glance</p>
                    </div>
                    <a href="../Logout.aspx" class="btn btn-outline-danger btn-sm">
                        <i class="fas fa-sign-out-alt"></i> Logout Session
                    </a>
                </div>
            </div>
        </div>

        <!-- Statistics Cards -->
        <div class="row">
            <div class="col-md-4">
                <div class="dashboard-card glass-card hover-lift text-center">
                    <i class="fas fa-book-reader fa-3x text-primary mb-3"></i>
                    <div class="stat-number">
                        <asp:Label ID="lblResources" runat="server">0</asp:Label>
                    </div>
                    <h5 class="text-muted">Resources Accessed</h5>
                </div>
            </div>
            <div class="col-md-4">
                <div class="dashboard-card glass-card hover-lift text-center">
                    <i class="fas fa-calendar-check fa-3x text-success mb-3"></i>
                    <div class="stat-number">
                        <asp:Label ID="lblSessions" runat="server">0</asp:Label>
                    </div>
                    <h5 class="text-muted">Upcoming Sessions</h5>
                </div>
            </div>
            <div class="col-md-4">
                <div class="dashboard-card glass-card hover-lift text-center">
                    <i class="fas fa-trophy fa-3x text-warning mb-3"></i>
                    <div class="stat-number">
                        <asp:Label ID="lblQuizzes" runat="server">0</asp:Label>
                    </div>
                    <h5 class="text-muted">Quizzes Taken</h5>
                </div>
            </div>
        </div>

        <!-- NEW: Study Hub Quick Access -->
        <div class="row mb-4">
            <div class="col-md-12">
                <div class="dashboard-card glass-card hover-lift border-0"
                    style="background: linear-gradient(135deg, rgba(0, 51, 102, 0.9), rgba(0, 102, 204, 0.8)); color: white; border: 1px solid rgba(255,255,255,0.2);">
                    <div class="row align-items-center">
                        <div class="col-md-9">
                            <h3 class="font-weight-bold text-white mb-2"><i class="fas fa-rocket mr-2"></i> Elevate Your Learning</h3>
                            <p class="text-white-50">Master your subjects with AI-powered quizzes, active-recall flashcards, and organized study spaces.</p>
                        </div>
                        <div class="col-md-3 text-end" style="text-align:right;">
                            <a href="NoteSpace.aspx" class="btn btn-light btn-lg px-4 shadow-sm rounded-pill">
                                <i class="fas fa-pen-fancy"></i> My Notes
                            </a>
                        </div>
                    </div>
                    <div class="row mt-4 pt-3 border-top border-white-50">
                        <div class="col-md-4">
                            <a href="Quizzes.aspx" class="btn btn-block btn-outline-light border-2 w-100 mb-2 py-2">
                                <i class="fas fa-brain"></i> Quiz Generator
                            </a>
                        </div>
                        <div class="col-md-4">
                            <a href="Flashcards.aspx" class="btn btn-block btn-outline-light border-2 w-100 mb-2 py-2">
                                <i class="fas fa-clone"></i> Flashcard Studio
                            </a>
                        </div>
                        <div class="col-md-4">
                            <a href="Resources.aspx" class="btn btn-block btn-outline-light border-2 w-100 mb-2 py-2">
                                <i class="fas fa-robot"></i> AI Learning Assistant
                            </a>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div class="row">
            <!-- Upcoming Sessions -->
            <div class="col-lg-8">
                <div class="dashboard-card">
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <h3><i class="fas fa-clock"></i> Upcoming Tutoring Sessions</h3>
                        <a href="BookTutor.aspx" class="btn btn-primary">Book New Session</a>
                    </div>

                    <asp:Repeater ID="rptSessions" runat="server">
                        <ItemTemplate>
                            <div class="session-card glass-card">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <h5 class="mb-1">
                                            <%# Eval("Subject") %>
                                        </h5>
                                        <p class="mb-0 text-muted">
                                            <i class="fas fa-user-tie"></i>
                                            <%# Eval("TutorName") %> |
                                                <i class="fas fa-calendar"></i>
                                                <%# Convert.ToDateTime(Eval("BookingDate")).ToString("MMM dd, yyyy") %>
                                                    |
                                                    <i class="fas fa-clock"></i>
                                                    <%# Eval("StartTime") %>
                                        </p>
                                    </div>
                                    <div class="d-flex align-items-center">
                                        <asp:HyperLink ID="lnkJoin" runat="server" 
                                            NavigateUrl='<%# "MeetingRoom.aspx?id=" + Eval("BookingId") %>' 
                                            CssClass="btn btn-sm btn-success mr-2" 
                                            Visible='<%# Eval("Status").ToString() == "Accepted" %>'>Join</asp:HyperLink>
                                        <span class='<%# "status-" + Eval("Status").ToString().ToLower() %>'>
                                            <%# Eval("Status") %>
                                        </span>
                                    </div>
                                </div>
                            </div>
                        </ItemTemplate>
                        <FooterTemplate>
                            <asp:Panel ID="pnlNoSessions" runat="server" Visible='<%# rptSessions.Items.Count == 0 %>'>
                                <div class="text-center py-5">
                                    <i class="fas fa-calendar-times fa-3x text-muted mb-3"></i>
                                    <p>No upcoming sessions. <a href="BookTutor.aspx">Book one now!</a></p>
                                </div>
                            </asp:Panel>
                        </FooterTemplate>
                    </asp:Repeater>
                </div>
            </div>

            <!-- Quick Actions -->
            <div class="col-lg-4">
                <div class="dashboard-card glass-card hover-lift h-100">
                    <h3 class="mb-4"><i class="fas fa-bolt text-warning"></i> Quick Actions</h3>
                    <div class="list-group list-group-flush bg-transparent">
                        <a href="Resources.aspx" class="list-group-item list-group-item-action bg-transparent border-0 px-0">
                            <i class="fas fa-search text-primary mr-2"></i> Browse Resources
                        </a>
                        <a href="Quizzes.aspx" class="list-group-item list-group-item-action bg-transparent border-0 px-0">
                            <i class="fas fa-vial text-success mr-2"></i> Take a Quiz
                        </a>
                        <a href="MyBookings.aspx" class="list-group-item list-group-item-action bg-transparent border-0 px-0">
                            <i class="fas fa-calendar-check text-info mr-2"></i> My Bookings & History
                        </a>
                        <a href="Library.aspx" class="list-group-item list-group-item-action bg-transparent border-0 px-0">
                            <i class="fas fa-book-reader text-warning mr-2"></i> Digital Library
                        </a>
                        <a href="CareerCenter.aspx" class="list-group-item list-group-item-action bg-transparent border-0 px-0">
                            <i class="fas fa-briefcase text-danger mr-2"></i> Career Center
                        </a>
                        <a href="Support.aspx" class="list-group-item list-group-item-action bg-transparent border-0 px-0">
                            <i class="fas fa-headset text-primary mr-2"></i> Help & Support
                        </a>
                        <a href="../Messages.aspx" class="list-group-item list-group-item-action bg-transparent border-0 px-0">
                            <i class="fas fa-comment-dots text-success mr-2"></i> My Messages
                        </a>
                        <a href="../Profile.aspx" class="list-group-item list-group-item-action bg-transparent border-0 px-0 border-top mt-2">
                            <i class="fas fa-user-circle text-secondary mr-2"></i> View My Profile
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </asp:Content>