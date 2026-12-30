<%@ Page Title="My Bookings" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="MyBookings.aspx.cs" Inherits="assignment_project.Student.MyBookings" %>

    <asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="row mb-4">
            <div class="col-md-12">
                <a href="Dashboard.aspx" class="btn btn-outline-secondary mb-3">
                    <i class="fas fa-arrow-left"></i> Back to Dashboard
                </a>
                <h2><i class="fas fa-list-ul"></i> My Booking History</h2>
                <p class="text-muted">Track the status of your tutoring sessions.</p>
            </div>
        </div>

        <div class="row">
            <div class="col-md-12">
                <div class="dashboard-card">
                    <asp:GridView ID="gvBookings" runat="server" AutoGenerateColumns="False"
                        CssClass="table table-hover" GridLines="None" OnRowDataBound="gvBookings_RowDataBound">
                        <Columns>
                            <asp:BoundField DataField="BookingDate" HeaderText="Date"
                                DataFormatString="{0:MMM dd, yyyy}" />
                            <asp:BoundField DataField="StartTime" HeaderText="Start" DataFormatString="{0:hh\:mm}" />
                            <asp:BoundField DataField="EndTime" HeaderText="End" DataFormatString="{0:hh\:mm}" />
                            <asp:BoundField DataField="TutorName" HeaderText="Tutor" />
                            <asp:BoundField DataField="Subject" HeaderText="Subject" />
                            <asp:TemplateField HeaderText="Status">
                                <ItemTemplate>
                                    <span class='<%# "status-" + Eval("Status").ToString().ToLower() %>'>
                                        <%# Eval("Status") %>
                                    </span>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:BoundField DataField="CreatedAt" HeaderText="Requested On"
                                DataFormatString="{0:MMM dd, hh:mm tt}" />
                            <asp:TemplateField HeaderText="Actions">
                                <ItemTemplate>
                                    <asp:HyperLink ID="lnkJoin" runat="server" Text="Join Meeting" NavigateUrl='<%# "MeetingRoom.aspx?room=" + Eval("BookingId") %>' 
                                        Visible='<%# Eval("Status").ToString() == "Accepted" %>' CssClass="btn btn-sm btn-success" />
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                        <EmptyDataTemplate>
                            <div class="text-center py-5">
                                <i class="fas fa-calendar-times fa-3x text-muted mb-3"></i>
                                <p>You haven't made any bookings yet. <a href="BookTutor.aspx">Book a tutor now!</a></p>
                            </div>
                        </EmptyDataTemplate>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </asp:Content>