<%@ Page Title="Session History" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="SessionHistory.aspx.cs" Inherits="assignment_project.Tutor.SessionHistory" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="row mb-4">
        <div class="col-md-12">
            <a href="Dashboard.aspx" class="btn btn-outline-secondary mb-3">
                <i class="fas fa-arrow-left"></i> Back to Dashboard
            </a>
            <h2><i class="fas fa-history"></i> Session History</h2>
            <p class="text-muted">View your past tutoring sessions and upcoming meetings.</p>
        </div>
    </div>

    <div class="row">
        <div class="col-md-12">
            <div class="dashboard-card">
                <asp:GridView ID="gvHistory" runat="server" AutoGenerateColumns="False"
                    CssClass="table table-hover" DataKeyNames="BookingId" OnRowCommand="gvHistory_RowCommand">
                    <Columns>
                        <asp:BoundField DataField="StudentName" HeaderText="Student" />
                        <asp:BoundField DataField="Subject" HeaderText="Subject" />
                        <asp:BoundField DataField="BookingDate" HeaderText="Date"
                            DataFormatString="{0:MMM dd, yyyy}" />
                        <asp:TemplateField HeaderText="Time">
                            <ItemTemplate>
                                <%# Eval("StartTime") %> - <%# Eval("EndTime") %>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Status">
                            <ItemTemplate>
                                <span class='<%# Eval("Status").ToString() == "Completed" ? "badge badge-success" : (Eval("Status").ToString() == "Accepted" ? "badge badge-primary" : "badge badge-secondary") %>'>
                                    <%# Eval("Status") %>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Actions">
                            <ItemTemplate>
                                <asp:HyperLink ID="lnkJoin" runat="server" Text="Join Meeting" NavigateUrl='<%# "MeetingRoom.aspx?room=" + Eval("BookingId") %>' 
                                    Visible='<%# Eval("Status").ToString() == "Accepted" %>' CssClass="btn btn-sm btn-success" />
                                <asp:LinkButton ID="btnComplete" runat="server" Text="Mark Completed" CommandName="Complete" CommandArgument='<%# Eval("BookingId") %>'
                                    Visible='<%# Eval("Status").ToString() == "Accepted" %>' CssClass="btn btn-sm btn-outline-info" />
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                    <EmptyDataTemplate>
                        <div class="text-center py-5">
                            <i class="fas fa-history fa-3x text-muted mb-3"></i>
                            <p>No session history available.</p>
                        </div>
                    </EmptyDataTemplate>
                </asp:GridView>
            </div>
        </div>
    </div>
</asp:Content>
