<%@ Page Title="Support" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Support.aspx.cs" Inherits="assignment_project.Tutor.Support" %>
<%@ Import Namespace="System.Web" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="row mb-4">
        <div class="col-md-12">
            <a href="Dashboard.aspx" class="btn btn-outline-secondary mb-3"><i class="fas fa-arrow-left"></i> Back to Dashboard</a>
            <h2><i class="fas fa-headset text-success"></i> Tutor Support</h2>
            <p class="text-muted">Need technical help or administrative assistance?</p>
        </div>
    </div>

    <div class="row">
        <div class="col-md-5">
            <div class="card glass-card hover-lift border-0 mb-4">
                <div class="card-body">
                    <h5 class="card-title mb-4">Get Help</h5>
                    <div class="form-group">
                        <label>Category</label>
                        <asp:DropDownList ID="ddlCategory" runat="server" CssClass="form-control mb-3">
                            <asp:ListItem>Technical Issue</asp:ListItem>
                            <asp:ListItem>Payment/Booking Problem</asp:ListItem>
                            <asp:ListItem>Content Dispute</asp:ListItem>
                            <asp:ListItem>Other</asp:ListItem>
                        </asp:DropDownList>
                        <label>Subject</label>
                        <asp:TextBox ID="txtSubject" runat="server" CssClass="form-control" placeholder="Summary"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <label>Description</label>
                        <asp:TextBox ID="txtDescription" runat="server" TextMode="MultiLine" Rows="5" CssClass="form-control" placeholder="Details..."></asp:TextBox>
                    </div>
                    <asp:Button ID="btnSubmit" runat="server" Text="Submit Request" CssClass="btn btn-success btn-block" OnClick="btnSubmit_Click" />
                </div>
            </div>
        </div>
        <div class="col-md-7">
            <div class="card glass-card hover-lift border-0">
                <div class="card-body">
                    <h5 class="card-title mb-4">My Requests</h5>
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
                            <asp:BoundField DataField="UpdatedAt" HeaderText="Updated" DataFormatString="{0:MMM dd}" />
                            <asp:TemplateField HeaderText="Actions">
                                <ItemTemplate>
                                    <asp:Button ID="btnViewDetails" runat="server" Text="View Details" CssClass="btn btn-sm btn-outline-secondary" />
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </div>

    <script>
        function showSupportReply(msg) {
            alert("Latest Update:\n\n" + msg);
            return false;
        }
    </script>
</asp:Content>
