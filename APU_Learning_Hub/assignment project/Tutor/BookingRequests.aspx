<%@ Page Title="Booking Requests" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="BookingRequests.aspx.cs" Inherits="assignment_project.Tutor.BookingRequests" %>

    <asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="row mb-4">
            <div class="col-md-12">
                <a href="Dashboard.aspx" class="btn btn-outline-secondary mb-3">
                    <i class="fas fa-arrow-left"></i> Back to Dashboard
                </a>
                <h2><i class="fas fa-tasks"></i> Student Booking Requests</h2>
                <p class="text-muted">Accept or reject tutoring requests from students.</p>
            </div>
        </div>

        <div class="row">
            <div class="col-md-12">
                <div class="dashboard-card">
                    <asp:GridView ID="gvRequests" runat="server" AutoGenerateColumns="False"
                        CssClass="table table-hover" DataKeyNames="BookingId" OnRowCommand="gvRequests_RowCommand">
                        <Columns>
                            <asp:BoundField DataField="StudentName" HeaderText="Student" />
                            <asp:BoundField DataField="Program" HeaderText="Program" />
                            <asp:BoundField DataField="Subject" HeaderText="Subject" />
                            <asp:BoundField DataField="BookingDate" HeaderText="Date"
                                DataFormatString="{0:MMM dd, yyyy}" />
                            <asp:TemplateField HeaderText="Time">
                                <ItemTemplate>
                                    <%# Eval("StartTime") %> - <%# Eval("EndTime") %>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:BoundField DataField="Notes" HeaderText="Notes" />
                            <asp:TemplateField HeaderText="Actions">
                                <ItemTemplate>
                                    <asp:LinkButton ID="btnAccept" runat="server" CommandName="Accept"
                                        CommandArgument='<%# Eval("BookingId") %>'
                                        CssClass="btn btn-sm btn-success mr-1">
                                        <i class="fas fa-check"></i> Accept
                                    </asp:LinkButton>
                                    <asp:LinkButton ID="btnReject" runat="server" CommandName="Reject"
                                        CommandArgument='<%# Eval("BookingId") %>' CssClass="btn btn-sm btn-danger">
                                        <i class="fas fa-times"></i> Reject
                                    </asp:LinkButton>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                        <EmptyDataTemplate>
                            <div class="text-center py-5">
                                <i class="fas fa-check-double fa-3x text-muted mb-3"></i>
                                <p>No pending requests at the moment.</p>
                            </div>
                        </EmptyDataTemplate>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </asp:Content>