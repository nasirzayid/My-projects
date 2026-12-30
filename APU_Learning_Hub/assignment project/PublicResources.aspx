<%@ Page Title="Public Resources" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="PublicResources.aspx.cs" Inherits="assignment_project.PublicResources" %>

    <asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="row mb-5">
            <div class="col-md-12 text-center">
                <h1 class="display-4">Free Educational Resources</h1>
                <p class="lead">Browse our public collection or <a href="Login.aspx">login</a> to see everything!</p>
            </div>
        </div>

        <div class="row">
            <asp:Repeater ID="rptPublicResources" runat="server">
                <ItemTemplate>
                    <div class="col-md-4 mb-4">
                        <div class="dashboard-card card-hover">
                            <h4>
                                <%# Eval("Title") %>
                            </h4>
                            <p class="text-muted">
                                <%# Eval("ModuleCode") %> | <%# Eval("Category") %>
                            </p>
                            <p>
                                <%# Eval("Description").ToString().Length> 100 ?
                                    Eval("Description").ToString().Substring(0, 100) + "..." : Eval("Description") %>
                            </p>
                            <div class="text-right">
                                <a href="Login.aspx" class="btn btn-sm btn-outline-primary">Download (Login
                                    required)</a>
                            </div>
                        </div>
                    </div>
                </ItemTemplate>
                <FooterTemplate>
                    <asp:Panel ID="pnlEmpty" runat="server" Visible='<%# rptPublicResources.Items.Count == 0 %>'>
                        <div class="col-md-12 text-center py-5">
                            <i class="fas fa-folder-open fa-3x text-muted mb-3"></i>
                            <p>No public resources available at the moment.</p>
                        </div>
                    </asp:Panel>
                </FooterTemplate>
            </asp:Repeater>
        </div>
    </asp:Content>