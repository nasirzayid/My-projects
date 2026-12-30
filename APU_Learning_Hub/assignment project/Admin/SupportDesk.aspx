<%@ Page Title="Support Desk" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="SupportDesk.aspx.cs" Inherits="assignment_project.Admin.SupportDesk" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="row mb-4">
        <div class="col-md-12">
            <a href="Dashboard.aspx" class="btn btn-outline-secondary mb-3"><i class="fas fa-arrow-left"></i> Back to Dashboard</a>
            <h2><i class="fas fa-headset text-danger"></i> Support Desk</h2>
            <p class="text-muted">Manage user inquiries and technical issues.</p>
        </div>
    </div>

    <div class="row">
        <div class="col-md-12">
            <div class="card shadow-sm">
                <div class="card-header bg-white">
                    <ul class="nav nav-tabs card-header-tabs" id="ticketTabs" role="tablist">
                        <li class="nav-item">
                            <a class="nav-link active" id="open-tab" data-toggle="tab" href="#open" role="tab">Open Tickets</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" id="resolved-tab" data-toggle="tab" href="#resolved" role="tab">Resolved</a>
                        </li>
                    </ul>
                </div>
                <div class="card-body">
                    <div class="tab-content">
                        <div class="tab-pane fade show active" id="open" role="tabpanel">
                            <asp:GridView ID="gvOpenTickets" runat="server" CssClass="table table-hover" AutoGenerateColumns="false" OnRowCommand="gvTickets_RowCommand" DataKeyNames="TicketId">
                                <Columns>
                                    <asp:BoundField DataField="TicketId" HeaderText="ID" />
                                    <asp:BoundField DataField="FullName" HeaderText="User" />
                                    <asp:BoundField DataField="Subject" HeaderText="Subject" />
                                    <asp:BoundField DataField="CreatedAt" HeaderText="Date" DataFormatString="{0:MMM dd, HH:mm}" />
                                    <asp:TemplateField HeaderText="Actions">
                                        <ItemTemplate>
                                            <asp:LinkButton ID="btnView" runat="server" CommandName="ViewTicket" CommandArgument='<%# Eval("TicketId") %>' CssClass="btn btn-sm btn-primary">Handle</asp:LinkButton>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                </Columns>
                                <EmptyDataTemplate>
                                    <div class="text-center py-4 text-muted">No open tickets. All caught up!</div>
                                </EmptyDataTemplate>
                            </asp:GridView>
                        </div>
                        <div class="tab-pane fade" id="resolved" role="tabpanel">
                            <asp:GridView ID="gvResolvedTickets" runat="server" CssClass="table table-hover" AutoGenerateColumns="false" OnRowCommand="gvTickets_RowCommand" DataKeyNames="TicketId">
                                <Columns>
                                    <asp:BoundField DataField="TicketId" HeaderText="ID" />
                                    <asp:BoundField DataField="FullName" HeaderText="User" />
                                    <asp:BoundField DataField="Subject" HeaderText="Subject" />
                                    <asp:BoundField DataField="UpdatedAt" HeaderText="Resolved On" DataFormatString="{0:MMM dd}" />
                                     <asp:TemplateField HeaderText="Actions">
                                        <ItemTemplate>
                                            <asp:LinkButton ID="btnView" runat="server" CommandName="ViewTicket" CommandArgument='<%# Eval("TicketId") %>' CssClass="btn btn-sm btn-outline-secondary">View</asp:LinkButton>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                </Columns>
                            </asp:GridView>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Ticket Detail Modal -->
    <asp:Panel ID="pnlTicketDetail" runat="server" Visible="false" CssClass="modal-backdrop-custom" style="position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.5); z-index: 1050; display: flex; align-items: center; justify-content: center;">
        <div class="modal-dialog modal-lg" style="width: 100%; max-width: 800px;">
            <div class="modal-content shadow-lg border-0">
                <div class="modal-header bg-light">
                    <h5 class="modal-title">Ticket #<asp:Label ID="lblTicketId" runat="server" />: <asp:Label ID="lblTicketSubject" runat="server" /></h5>
                    <asp:LinkButton ID="btnClose" runat="server" OnClick="btnClose_Click" CssClass="close">&times;</asp:LinkButton>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="text-muted small mb-1">Issue Description</label>
                        <div class="p-3 bg-light rounded"><asp:Literal ID="ltlDescription" runat="server" /></div>
                    </div>
                    <hr />
                    <div class="form-group">
                        <label class="font-weight-bold">Admin Response</label>
                        <asp:TextBox ID="txtAdminReply" runat="server" TextMode="MultiLine" Rows="5" CssClass="form-control" placeholder="Write your reply here..."></asp:TextBox>
                    </div>
                </div>
                <div class="modal-footer">
                    <asp:Button ID="btnResolve" runat="server" Text="Save and Resolve" OnClick="btnResolve_Click" CssClass="btn btn-success" />
                    <asp:Button ID="btnUpdate" runat="server" Text="Update Reply" OnClick="btnUpdate_Click" CssClass="btn btn-primary" />
                </div>
            </div>
        </div>
    </asp:Panel>
</asp:Content>
