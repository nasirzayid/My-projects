<%@ Page Language="C#" AutoEventWireup="true" CodeFile="AIDiagnostics.aspx.cs" Inherits="assignment_project.AIDiagnostics" %>
<!DOCTYPE html>
<html>
<head runat="server">
    <title>AI Diagnostics - APU Learning Hub</title>
    <link href="Content/bootstrap.min.css" rel="stylesheet" />
    <style>
        body { padding: 20px; background: #f8f9fa; }
        .log-box { background: #333; color: #0f0; padding: 15px; border-radius: 5px; font-family: monospace; min-height: 200px; white-space: pre-wrap; margin-bottom: 20px; }
        .status-badge { font-weight: bold; padding: 5px 10px; border-radius: 4px; }
        .status-ok { background: #d4edda; color: #155724; }
        .status-error { background: #f8d7da; color: #721c24; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="container">
            <h3>AI Provider Diagnostics</h3>
            <hr />
            
            <div class="row">
                <div class="col-md-6">
                    <div class="card mb-4 shadow-sm">
                        <div class="card-header bg-primary text-white">Groq Diagnostic</div>
                        <div class="card-body">
                            <p>Model: <asp:Literal ID="ltlGroqModel" runat="server" /></p>
                            <asp:Button ID="btnTestGroq" runat="server" Text="Test Groq" CssClass="btn btn-primary" OnClick="btnTestGroq_Click" />
                            <div class="mt-3">
                                Status: <asp:Label ID="lblGroqStatus" runat="server" Text="Pending" CssClass="status-badge" />
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-md-6">
                    <div class="card mb-4 shadow-sm">
                        <div class="card-header bg-info text-white">Gemini Diagnostic</div>
                        <div class="card-body">
                            <p>Model: <asp:Literal ID="ltlGeminiModel" runat="server" /></p>
                            <asp:Button ID="btnTestGemini" runat="server" Text="Test Gemini" CssClass="btn btn-info" OnClick="btnTestGemini_Click" />
                            <div class="mt-3">
                                Status: <asp:Label ID="lblGeminiStatus" runat="server" Text="Pending" CssClass="status-badge" />
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="card">
                <div class="card-header">Diagnostic Output Log</div>
                <div class="log-box" id="logBox"><asp:Literal ID="ltlLog" runat="server" /></div>
            </div>
            
            <div class="mt-3">
                <a href="Login.aspx" class="btn btn-link">Back to Login</a>
            </div>
        </div>
    </form>
</body>
</html>
