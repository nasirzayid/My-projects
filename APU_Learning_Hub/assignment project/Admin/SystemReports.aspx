<%@ Page Title="Platform Reports" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="SystemReports.aspx.cs" Inherits="assignment_project.Admin.SystemReports" %>

    <asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
        <style>
            .report-card {
                background: #fff;
                border-radius: 12px;
                padding: 24px;
                box-shadow: 0 2px 12px rgba(0, 0, 0, .05);
                margin-bottom: 24px;
                height: 100%;
            }

            .stat-icon {
                font-size: 2.5rem;
                opacity: 0.3;
                position: absolute;
                right: 20px;
                top: 20px;
            }

            .report-header {
                border-bottom: 2px solid #f8f9fa;
                margin-bottom: 20px;
                padding-bottom: 10px;
                display: flex;
                justify-content: space-between;
                align-items: center;
            }

            @media print {

                .btn-print,
                .btn-back,
                header,
                footer,
                .navbar {
                    display: none !important;
                }

                .container {
                    max-width: 100% !important;
                    width: 100% !important;
                    margin: 0 !important;
                    padding: 0 !important;
                }

                .report-card {
                    box-shadow: none;
                    border: 1px solid #ddd;
                }
            }
        </style>

        <div class="row mb-4 btn-back">
            <div class="col-md-12">
                <a href="Dashboard.aspx" class="btn btn-outline-secondary mb-3">
                    <i class="fas fa-arrow-left"></i> Back to Dashboard
                </a>
                <div class="d-flex justify-content-between align-items-center">
                    <h2><i class="fas fa-chart-pie text-info"></i> Platform Reports</h2>
                    <button type="button" class="btn btn-primary btn-print" onclick="window.print()">
                        <i class="fas fa-print"></i> Print Full Report
                    </button>
                </div>
                <p class="text-muted">Generated on <%= DateTime.Now.ToString("f") %>
                </p>
            </div>
        </div>

        <!-- Summary Tiles -->
        <div class="row mb-4">
            <div class="col-md-3">
                <div class="report-card position-relative overflow-hidden" style="border-left: 5px solid #007bff;">
                    <i class="fas fa-users stat-icon"></i>
                    <h6 class="text-muted text-uppercase mb-2">Total Users</h6>
                    <h2 class="font-weight-bold">
                        <asp:Literal ID="ltlTotalUsers" runat="server" Text="0" />
                    </h2>
                    <div class="small">
                        <span class="text-success font-weight-bold">
                            <asp:Literal ID="ltlStudents" runat="server" /> Students
                        </span> |
                        <span class="text-info font-weight-bold">
                            <asp:Literal ID="ltlTutors" runat="server" /> Tutors
                        </span>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="report-card position-relative overflow-hidden" style="border-left: 5px solid #28a745;">
                    <i class="fas fa-book stat-icon"></i>
                    <h6 class="text-muted text-uppercase mb-2">Total Resources</h6>
                    <h2 class="font-weight-bold">
                        <asp:Literal ID="ltlTotalResources" runat="server" Text="0" />
                    </h2>
                    <div class="small text-muted">Uploaded by staff & tutors</div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="report-card position-relative overflow-hidden" style="border-left: 5px solid #ffc107;">
                    <i class="fas fa-calendar-check stat-icon"></i>
                    <h6 class="text-muted text-uppercase mb-2">Total Bookings</h6>
                    <h2 class="font-weight-bold">
                        <asp:Literal ID="ltlTotalBookings" runat="server" Text="0" />
                    </h2>
                    <div class="small text-muted">Tutoring sessions scheduled</div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="report-card position-relative overflow-hidden" style="border-left: 5px solid #17a2b8;">
                    <i class="fas fa-eye stat-icon"></i>
                    <h6 class="text-muted text-uppercase mb-2">Engagement</h6>
                    <h2 class="font-weight-bold">
                        <asp:Literal ID="ltlTotalViews" runat="server" Text="0" />
                    </h2>
                    <div class="small text-muted">Total resource views/downloads</div>
                </div>
            </div>
        </div>

        <div class="row">
            <!-- Resource Popularity -->
            <div class="col-md-8">
                <div class="report-card">
                    <div class="report-header">
                        <h5 class="mb-0"><i class="fas fa-fire text-danger mr-2"></i> Most Popular Resources</h5>
                    </div>
                    <div class="table-responsive">
                        <asp:GridView ID="gvPopularResources" runat="server" CssClass="table table-hover border-0"
                            AutoGenerateColumns="False" GridLines="None">
                            <Columns>
                                <asp:BoundField DataField="Title" HeaderText="Resource Name" />
                                <asp:BoundField DataField="Category" HeaderText="Category" />
                                <asp:BoundField DataField="ModuleCode" HeaderText="Module" />
                                <asp:TemplateField HeaderText="Views">
                                    <ItemTemplate>
                                        <span class="badge badge-pill badge-primary">
                                            <%# Eval("ViewCount") %>
                                        </span>
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>
                            <EmptyDataTemplate>
                                <div class="text-center py-4 text-muted">No engagement data available yet.</div>
                            </EmptyDataTemplate>
                        </asp:GridView>
                    </div>
                </div>
            </div>

            <!-- Registration Trends -->
            <div class="col-md-4">
                <div class="report-card">
                    <div class="report-header">
                        <h5 class="mb-0"><i class="fas fa-chart-line text-info mr-2"></i> Registration Trends</h5>
                    </div>
                    <div class="table-responsive">
                        <asp:GridView ID="gvRegistrationTrends" runat="server" CssClass="table table-sm border-0" AutoGenerateColumns="false" GridLines="None">
                            <Columns>
                                <asp:BoundField DataField="Month" HeaderText="Month" />
                                <asp:BoundField DataField="RegCount" HeaderText="New Users" />
                            </Columns>
                        </asp:GridView>
                    </div>
                </div>
            </div>

            <!-- Booking Status Breakdown -->
            <div class="col-md-4">
                <div class="report-card">
                    <div class="report-header">
                        <h5 class="mb-0"><i class="fas fa-tasks text-warning mr-2"></i> Booking Status</h5>
                    </div>
                    <asp:Repeater ID="rptBookingStatus" runat="server">
                        <ItemTemplate>
                            <div class="mb-3">
                                <div class="d-flex justify-content-between mb-1">
                                    <span class="small font-weight-bold">
                                        <%# Eval("Status") %>
                                    </span>
                                    <span class="small text-muted">
                                        <%# Eval("Count") %>
                                    </span>
                                </div>
                                <div class="progress" style="height: 8px;">
                                    <div class="progress-bar <%# GetProgressBarClass(Eval(" Status").ToString()) %>"
                                        role="progressbar"
                                        style='<%# "width: " + GetPercentage(Eval("Count")) + "%" %>'></div>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </div>
        </div>

        <!-- Active Tutors -->
        <div class="row mt-4 mb-5">
            <div class="col-md-12">
                <div class="report-card">
                    <div class="report-header">
                        <h5 class="mb-0"><i class="fas fa-star text-warning mr-2"></i> Tutor Performance Summary</h5>
                    </div>
                    <asp:GridView ID="gvTutorPerformance" runat="server" CssClass="table" AutoGenerateColumns="False">
                        <Columns>
                            <asp:BoundField DataField="FullName" HeaderText="Tutor Name" />
                            <asp:BoundField DataField="AvailabilityCount" HeaderText="Slots Offered" />
                            <asp:BoundField DataField="BookingCount" HeaderText="Total Bookings" />
                            <asp:TemplateField HeaderText="Efficiency">
                                <ItemTemplate>
                                    <%# GetEfficiency(Eval("BookingCount"), Eval("AvailabilityCount")) %>%
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                        <EmptyDataTemplate>
                            <div class="text-center py-4 text-muted">Not enough data to calculate performance.</div>
                        </EmptyDataTemplate>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </asp:Content>