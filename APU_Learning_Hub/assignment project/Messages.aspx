<%@ Page Title="Messages" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Messages.aspx.cs" Inherits="assignment_project.Messages" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        .chat-container { height: 600px; display: flex; background: white; border-radius: 15px; overflow: hidden; box-shadow: 0 5px 15px rgba(0,0,0,0.05); }
        .user-list { width: 300px; border-right: 1px solid #eee; overflow-y: auto; background: #fafafa; }
        .chat-area { flex: 1; display: flex; flex-direction: column; }
        .chat-header { padding: 15px 25px; border-bottom: 1px solid #eee; display: flex; align-items: center; justify-content: space-between; }
        .message-list { flex: 1; padding: 25px; overflow-y: auto; display: flex; flex-direction: column; gap: 15px; background: #fff; }
        .message-item { max-width: 70%; padding: 12px 18px; border-radius: 20px; font-size: 0.95rem; }
        .message-sent { align-self: flex-end; background: var(--apu-primary); color: white; border-bottom-right-radius: 2px; }
        .message-received { align-self: flex-start; background: #f0f2f5; color: #333; border-bottom-left-radius: 2px; }
        .chat-input { padding: 20px; border-top: 1px solid #eee; background: #fff; }
        .user-item { padding: 15px 20px; cursor: pointer; border-bottom: 1px solid #f0f0f0; transition: background 0.2s; }
        .user-item:hover { background: #f0f7ff; }
        .user-item.active { background: #e6f0ff; border-left: 4px solid var(--apu-primary); }
    </style>

    <div class="mb-3">
        <a href='<%= ResolveUrl(Session["Role"] != null && Session["Role"].ToString() == "Admin" ? "~/Admin/Dashboard.aspx" : (Session["Role"] != null && Session["Role"].ToString() == "Tutor" ? "~/Tutor/Dashboard.aspx" : "~/Student/Dashboard.aspx")) %>' 
           class="btn btn-outline-secondary">
            <i class="fas fa-arrow-left"></i> Back to Dashboard
        </a>
    </div>

    <div class="chat-container animate__animated animate__fadeIn">
        <div class="user-list">
            <div class="p-3 border-bottom font-weight-bold">Recent Chats</div>
            <asp:Repeater ID="rptUsers" runat="server">
                <ItemTemplate>
                    <a href='<%# "Messages.aspx?to=" + Eval("UserId") %>' 
                       class='<%# "user-item d-block " + (Eval("UserId").ToString() == Request.QueryString["to"] ? "active" : "") %>'>
                        <div class="font-weight-bold"><i class="fas fa-user-circle mr-2"></i> <%# Eval("FullName") %></div>
                        <div class="small text-muted"><%# Eval("Role") %></div>
                    </a>
                </ItemTemplate>
            </asp:Repeater>
            <asp:PlaceHolder ID="phNoUsers" runat="server" Visible="false">
                <div class="p-4 text-center text-muted small">No other approved users found.</div>
            </asp:PlaceHolder>
        </div>
        
        <div class="chat-area">
            <asp:Panel ID="pnlChat" runat="server" Visible="false" CssClass="h-100 d-flex flex-column">
                <div class="chat-header">
                    <h5 class="mb-0"><asp:Literal ID="ltlChatWith" runat="server" /></h5>
                    <span class="badge badge-success">Online</span>
                </div>
                
                <div class="message-list" id="msgList">
                    <asp:Repeater ID="rptMessages" runat="server">
                        <ItemTemplate>
                            <div class='<%# "message-item " + (Eval("SenderId").ToString() == Session["UserId"].ToString() ? "message-sent shadow-sm" : "message-received") %>'>
                                <%# Eval("MessageText") %>
                                <div class="x-small text-right mt-1 opacity-70" style="font-size:0.7rem;">
                                    <%# Eval("SentAt", "{0:HH:mm}") %>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
                
                <div class="chat-input">
                    <div class="input-group">
                        <asp:TextBox ID="txtMessage" runat="server" CssClass="form-control" placeholder="Type a message..." onkeydown="if(event.keyCode==13){__doPostBack('btnSend',''); return false;}"></asp:TextBox>
                        <div class="input-group-append">
                            <asp:LinkButton ID="btnSend" runat="server" OnClick="btnSend_Click" CssClass="btn btn-primary px-4"><i class="fas fa-paper-plane"></i></asp:LinkButton>
                        </div>
                    </div>
                </div>
            </asp:Panel>
            
            <asp:Panel ID="pnlNoChat" runat="server" CssClass="h-100 d-flex flex-column align-items-center justify-content-center text-muted">
                <i class="fas fa-comments fa-4x mb-3 opacity-20"></i>
                <p>Select a user to start chatting</p>
            </asp:Panel>
        </div>
    </div>

    <script>
        window.onload = function() {
            var msgList = document.getElementById('msgList');
            if (msgList) msgList.scrollTop = msgList.scrollHeight;
        };
    </script>
</asp:Content>
