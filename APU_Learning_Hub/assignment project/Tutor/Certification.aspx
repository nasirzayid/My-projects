<%@ Page Title="My Certification" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeFile="Certification.aspx.cs" Inherits="assignment_project.Tutor.Certification" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="row mb-4">
        <div class="col-md-12">
            <a href="Dashboard.aspx" class="btn btn-outline-secondary mb-3">
                <i class="fas fa-arrow-left"></i> Back to Dashboard
            </a>
            <h2><i class="fas fa-certificate"></i> My Certification</h2>
            <p class="text-muted">View your tutoring progress and certificates.</p>
        </div>
    </div>

    <div class="row">
        <div class="col-md-12">
            <div class="dashboard-card glass-card hover-lift text-center py-5 border-0">
                <i class="fas fa-award fa-6x text-warning mb-4 animate__animated animate__pulse animate__infinite"></i>
                <h2 class="font-weight-bold mb-3">Tutoring Recognition Program</h2>
                <p class="lead text-muted mb-5">Scale your career by helping others. Reach milestones to earn official certifications.</p>
                
                <div class="progress mb-4" style="height: 35px; border-radius: 20px; background: rgba(0,0,0,0.05); overflow: hidden; padding: 4px;">
                    <asp:Panel ID="pnlProgressBar" runat="server" CssClass="progress-bar rounded-pill" role="progressbar" 
                        style="background: linear-gradient(90deg, #28a745, #34ce57); box-shadow: 0 4px 15px rgba(40,167,69,0.3); transition: width 1s ease-in-out;"></asp:Panel>
                </div>
                
                <h3 class="font-weight-bold text-primary mb-4">
                    <asp:Label ID="lblHoursCompleted" runat="server">0</asp:Label> 
                    <span class="text-muted" style="font-size: 1.5rem;">/ 10 Hours Completed</span>
                </h3>

                <asp:Panel ID="pnlNotEligible" runat="server" CssClass="alert alert-info d-inline-block border-0 rounded-pill px-4">
                    <i class="fas fa-info-circle mr-2"></i> Almost there! Complete 10 hours to unlock your <strong>Certified Tutor</strong> rank.
                </asp:Panel>

                <asp:Panel ID="pnlEligible" runat="server" Visible="false">
                    <div class="alert alert-success d-inline-block border-0 px-5 py-4 rounded-xl shadow-sm" style="background: rgba(40, 167, 69, 0.1);">
                        <h3 class="font-weight-bold text-success mb-2"><i class="fas fa-check-circle"></i> Milestone Achieved!</h3>
                        <p class="mb-4">You are now eligible for official recognition.</p>
                        <asp:Button ID="btnDownloadCert" runat="server" Text="Claim My Certificate" 
                            CssClass="btn btn-warning btn-lg px-5 shadow rounded-pill font-weight-bold text-white mb-2" 
                            OnClick="btnDownloadCert_Click" style="background: linear-gradient(135deg, #f1c40f, #f39c12); border:none;" />
                        <p class="small text-muted mt-2">(Ready for hi-res print & download)</p>
                    </div>
                </asp:Panel>
            </div>
        </div>
    </div>
</asp:Content>
