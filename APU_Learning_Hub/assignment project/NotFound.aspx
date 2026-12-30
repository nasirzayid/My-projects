<%@ Page Title="Not Found" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="NotFound.aspx.cs" Inherits="assignment_project.NotFound" %>

    <asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="container text-center py-5">
            <i class="fas fa-search fa-5x text-muted mb-4"></i>
            <h1>404 - Page Not Found</h1>
            <p class="lead">The page you are looking for might have been removed or is temporarily unavailable.</p>
            <a href="Default.aspx" class="btn btn-primary mt-3">Back to Home</a>
        </div>
    </asp:Content>