<%@ Page Title="Error" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Error.aspx.cs"
    Inherits="assignment_project.Error" %>

    <asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="container text-center py-5">
            <i class="fas fa-exclamation-triangle fa-5x text-danger mb-4"></i>
            <h1>Oops! Something went wrong.</h1>
            <p class="lead">An unexpected error occurred. Please try again later or contact support.</p>
            <a href="Default.aspx" class="btn btn-primary mt-3">Back to Home</a>
        </div>
    </asp:Content>