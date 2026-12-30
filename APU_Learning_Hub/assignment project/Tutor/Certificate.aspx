<%@ Page Title="Certification" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Certificate.aspx.cs" Inherits="assignment_project.Tutor.Certificate" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Dancing+Script:wght@700&family=Playfair+Display:ital,wght@0,600;1,600&display=swap');

        .certificate-container {
            max-width: 900px;
            margin: 40px auto;
            padding: 40px;
            background: #fff;
            position: relative;
            box-shadow: 0 10px 40px rgba(0,0,0,0.15);
            border: 20px solid #f8f9fa;
            border-image: linear-gradient(135deg, #d4af37, #f7e08a, #d4af37) 30;
            text-align: center;
            color: #333;
        }

        .certificate-inner {
            border: 2px solid #d4af37;
            padding: 40px;
            height: 100%;
        }

        .cert-header {
            font-family: 'Playfair Display', serif;
            font-size: 48px;
            margin-bottom: 10px;
            color: #d4af37;
            text-transform: uppercase;
            letter-spacing: 5px;
        }

        .cert-sub {
            font-family: 'Playfair Display', serif;
            font-size: 20px;
            margin-bottom: 40px;
            font-style: italic;
        }

        .cert-name {
            font-family: 'Dancing Script', cursive;
            font-size: 64px;
            margin: 20px 0;
            color: #1a2a6c;
            border-bottom: 2px solid #eee;
            display: inline-block;
            padding: 0 40px;
        }

        .cert-body {
            font-size: 22px;
            line-height: 1.6;
            margin-bottom: 40px;
        }

        .tier-badge {
            font-size: 24px;
            font-weight: bold;
            padding: 10px 30px;
            border-radius: 50px;
            display: inline-block;
            margin-bottom: 20px;
        }

        .badge-bronze { background: #cd7f32; color: #fff; }
        .badge-silver { background: #c0c0c0; color: #333; }
        .badge-gold { background: #ffd700; color: #333; }

        .cert-footer {
            display: flex;
            justify-content: space-between;
            margin-top: 60px;
            font-family: 'Playfair Display', serif;
        }

        .signature {
            border-top: 1px solid #aaa;
            padding-top: 10px;
            width: 200px;
        }

        .official-seal {
            width: 120px;
            height: 120px;
            background: #d4af37;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #fff;
            font-weight: bold;
            margin: 0 auto;
            position: absolute;
            bottom: 40px;
            right: 40px;
            box-shadow: 0 5px 15px rgba(212, 175, 55, 0.4);
            transform: rotate(-15deg);
        }

        @media print {
            .btn-print, .nav-blur, footer { display: none !important; }
            body { background: white !important; }
            .certificate-container { box-shadow: none; margin: 0; border: 15px solid #d4af37; }
        }
    </style>

    <div class="text-center mb-4 mt-4">
        <button type="button" class="btn btn-primary btn-print px-4 py-2" onclick="window.print()">
            <i class="fas fa-print"></i> Download / Print Certificate
        </button>
        <a href="Dashboard.aspx" class="btn btn-outline-secondary btn-print px-4 py-2 ml-2">Back to Dashboard</a>
    </div>

    <div class="certificate-container">
        <div class="certificate-inner">
            <div class="cert-header">Certificate</div>
            <div class="cert-sub">of Professional Excellence</div>
            
            <div class="cert-body">
                This is to certify that
            </div>
            
            <div class="cert-name">
                <asp:Literal ID="ltlTutorName" runat="server"></asp:Literal>
            </div>
            
            <div class="cert-body mt-3">
                has successfully achieved the rank of
            </div>

            <div id="divTier" runat="server" class="tier-badge">
                <asp:Literal ID="ltlTierName" runat="server"></asp:Literal>
            </div>

            <div class="cert-body">
                by completing <strong><asp:Literal ID="ltlHours" runat="server"></asp:Literal>+</strong> 
                verified tutoring hours on the APU Learning Platform.
            </div>

            <div class="cert-footer">
                <div class="signature">
                    <strong>Tutor Lead</strong><br />
                    APU Support
                </div>
                <div class="signature">
                    <strong>Date Issued</strong><br />
                    <asp:Literal ID="ltlDate" runat="server"></asp:Literal>
                </div>
            </div>

            <div class="official-seal">
                OFFICIAL<br />SEAL
            </div>
        </div>
    </div>
</asp:Content>
