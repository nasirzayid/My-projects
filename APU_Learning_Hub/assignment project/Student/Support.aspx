<%@ Page Title="Support" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Support.aspx.cs" Inherits="assignment_project.Student.Support" %>
<%@ Import Namespace="System.Web" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="row mb-4">
        <div class="col-md-12">
            <a href="Dashboard.aspx" class="btn btn-outline-secondary mb-3"><i class="fas fa-arrow-left"></i> Back to Dashboard</a>
            <h2><i class="fas fa-question-circle text-info"></i> Help & Support</h2>
            <p class="text-muted">Need help? Create a ticket and our team will get back to you.</p>
        </div>
    </div>

    <div class="row">
        <div class="col-md-5">
            <div class="card glass-card hover-lift border-0 mb-4">
                <div class="card-body">
                    <h5 class="card-title mb-4">Create New Ticket</h5>
                    <div class="form-group">
                        <label>Subject</label>
                        <asp:TextBox ID="txtSubject" runat="server" CssClass="form-control" placeholder="Brief summary of the issue"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <label>Description</label>
                        <asp:TextBox ID="txtDescription" runat="server" TextMode="MultiLine" Rows="5" CssClass="form-control" placeholder="Describe your issue in detail..."></asp:TextBox>
                    </div>
                    <asp:Button ID="btnSubmit" runat="server" Text="Submit Ticket" CssClass="btn btn-primary btn-block" OnClick="btnSubmit_Click" />
                </div>
            </div>
        </div>
        <div class="col-md-7">
            <div class="card glass-card hover-lift border-0">
                <div class="card-body">
                    <h5 class="card-title mb-4">My Tickets</h5>
                    <asp:GridView ID="gvMyTickets" runat="server" CssClass="table table-hover border-0" AutoGenerateColumns="False" GridLines="None" OnRowDataBound="gvMyTickets_RowDataBound">
                        <Columns>
                            <asp:BoundField DataField="Subject" HeaderText="Subject" />
                            <asp:TemplateField HeaderText="Status">
                                <ItemTemplate>
                                    <span class='<%# Eval("Status").ToString() == "Open" ? "badge badge-warning" : "badge badge-success" %>'>
                                        <%# Eval("Status") %>
                                    </span>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:BoundField DataField="CreatedAt" HeaderText="Date" DataFormatString="{0:MMM dd}" />
                            <asp:TemplateField HeaderText="Response">
                                <ItemTemplate>
                                    <asp:Button ID="btnViewReply" runat="server" Text="View Reply" CssClass="btn btn-sm btn-outline-info" />
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                        <EmptyDataTemplate>
                            <div class="text-center py-4 text-muted">You haven't created any tickets yet.</div>
                        </EmptyDataTemplate>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </div>

    <script>
        function showSupportReply(msg) {
            alert("Admin response:\n\n" + msg);
            return false;
        }
    </script>
</asp:Content>
