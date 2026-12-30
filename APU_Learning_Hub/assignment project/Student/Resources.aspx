<%@ Page Title="Learning Resources" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" Async="true"
    CodeBehind="Resources.aspx.cs" Inherits="assignment_project.Student.Resources" %>

    <asp:Content ID="HeadContent" ContentPlaceHolderID="HeadContent" runat="server">
        <style>
            .resource-card {
                border-radius: 20px;
                overflow: hidden;
                margin-bottom: 24px;
            }

            .resource-header {
                padding: 14px 18px;
                display: flex;
                justify-content: space-between;
                align-items: center;
            }

            .resource-body {
                padding: 18px;
            }

            .resource-type-yt {
                background: linear-gradient(90deg, #ff0000, #ff5c5c);
            }

            .resource-type-file {
                background: linear-gradient(90deg, #003366, #0066CC);
            }

            .resource-type-link {
                background: linear-gradient(90deg, #1a7a34, #28a745);
            }

            .resource-type-yt *,
            .resource-type-file *,
            .resource-type-link * {
                color: #fff;
            }

            .yt-embed {
                width: 100%;
                aspect-ratio: 16/9;
                border: none;
                border-radius: 0;
            }

            /* ── AI CHAT PANEL ── */
            #ai-panel {
                position: fixed;
                right: 0;
                top: 60px;
                width: 380px;
                height: calc(100vh - 60px);
                background: rgba(255, 255, 255, 0.9);
                backdrop-filter: blur(15px);
                box-shadow: -10px 0 30px rgba(0, 0, 0, 0.1);
                display: flex;
                flex-direction: column;
                z-index: 1000;
                transform: translateX(100%);
                transition: transform .4s cubic-bezier(.4, 0, .2, 1);
                border-radius: 20px 0 0 20px;
                border-left: 1px solid rgba(255, 255, 255, 0.3);
            }

            #ai-panel.open {
                transform: translateX(0);
            }

            #ai-fab {
                position: fixed;
                right: 20px;
                bottom: 24px;
                width: 56px;
                height: 56px;
                border-radius: 50%;
                background: linear-gradient(135deg, #003366, #0066CC);
                color: #fff;
                font-size: 22px;
                border: none;
                box-shadow: 0 4px 16px rgba(0, 102, 204, .4);
                cursor: pointer;
                z-index: 1001;
                display: flex;
                align-items: center;
                justify-content: center;
                transition: transform .2s;
            }

            #ai-fab:hover {
                transform: scale(1.1);
            }

            #ai-header {
                background: linear-gradient(135deg, #003366, #0066CC);
                color: #fff;
                padding: 16px 20px;
                display: flex;
                justify-content: space-between;
                align-items: center;
                border-radius: 12px 0 0 0;
            }

            #ai-messages {
                flex: 1;
                overflow-y: auto;
                padding: 16px;
                display: flex;
                flex-direction: column;
                gap: 10px;
            }

            #ai-input-area {
                padding: 12px;
                border-top: 1px solid #eee;
                display: flex;
                gap: 8px;
            }

            #ai-input {
                flex: 1;
                border-radius: 20px;
                border: 1px solid #ddd;
                padding: 8px 14px;
                font-size: .85rem;
            }

            #ai-send {
                background: #0066CC;
                color: #fff;
                border: none;
                border-radius: 20px;
                padding: 8px 16px;
                cursor: pointer;
            }

            .msg-user {
                align-self: flex-end;
                background: #0066CC;
                color: #fff;
                padding: 8px 14px;
                border-radius: 18px 18px 4px 18px;
                max-width: 80%;
                font-size: .85rem;
            }

            .msg-ai {
                align-self: flex-start;
                background: #f1f3f5;
                color: #333;
                padding: 8px 14px;
                border-radius: 18px 18px 18px 4px;
                max-width: 85%;
                font-size: .85rem;
            }

            .msg-ai.loading {
                opacity: .6;
            }

            .quick-btns {
                display: flex;
                flex-wrap: wrap;
                gap: 6px;
                padding: 0 16px 10px;
            }

            .quick-btn {
                font-size: .75rem;
                padding: 4px 10px;
                border: 1px solid #0066CC;
                color: #0066CC;
                background: #fff;
                border-radius: 12px;
                cursor: pointer;
            }

            .quick-btn:hover {
                background: #0066CC;
                color: #fff;
            }

            #ai-context-label {
                font-size: .7rem;
                background: rgba(255, 255, 255, .2);
                padding: 3px 8px;
                border-radius: 10px;
                max-width: 180px;
                overflow: hidden;
                text-overflow: ellipsis;
                white-space: nowrap;
            }
        </style>
    </asp:Content>

    <asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">

        <div class="row mb-4">
            <div class="col-md-8">
                <a href="Dashboard.aspx" class="btn btn-outline-secondary mb-3">
                    <i class="fas fa-arrow-left"></i> Back to Dashboard
                </a>
                <h2><i class="fas fa-book-open"></i> Learning Resources</h2>
                <p class="text-muted">Browse study materials, videos, and links. Click the <i class="fas fa-robot"></i> button to ask the AI
                    tutor!</p>
            </div>
            <div class="col-md-4 text-right">
                <div class="input-group">
                    <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control"
                        placeholder="Search resources..." />
                    <div class="input-group-append">
                        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-primary"
                            OnClick="btnSearch_Click" />
                    </div>
                </div>
            </div>
        </div>

        <div class="row mb-4">
            <div class="col-md-3">
                <asp:DropDownList ID="ddlCategory" runat="server" CssClass="form-control" AutoPostBack="true"
                    OnSelectedIndexChanged="Filter_Changed">
                    <asp:ListItem Value="">All Categories</asp:ListItem>
                    <asp:ListItem Value="Lecture Notes">Lecture Notes</asp:ListItem>
                    <asp:ListItem Value="Tutorial">Tutorial</asp:ListItem>
                    <asp:ListItem Value="Past Papers">Past Papers</asp:ListItem>
                    <asp:ListItem Value="Lab Exercises">Lab Exercises</asp:ListItem>
                    <asp:ListItem Value="Reference">Reference</asp:ListItem>
                    <asp:ListItem Value="Video">Video</asp:ListItem>
                    <asp:ListItem Value="Other">Other</asp:ListItem>
                </asp:DropDownList>
            </div>
            <div class="col-md-3">
                <asp:DropDownList ID="ddlType" runat="server" CssClass="form-control" AutoPostBack="true"
                    OnSelectedIndexChanged="Filter_Changed">
                    <asp:ListItem Value="">All Types</asp:ListItem>
                    <asp:ListItem Value="YouTube">&#9654; YouTube Videos</asp:ListItem>
                    <asp:ListItem Value="File">&#128193; Files</asp:ListItem>
                    <asp:ListItem Value="Link">&#128279; Web Links</asp:ListItem>
                </asp:DropDownList>
            </div>
        </div>

        <div class="row">
            <asp:Repeater ID="rptResources" runat="server">
                <ItemTemplate>
                    <div class="col-md-6 col-lg-4">
                        <div class="resource-card glass-card hover-lift">

                            <%-- Header bar coloured by type --%>
                                <div class="resource-header
                            <%# Eval("ResourceType").ToString()=="YouTube" ? "resource-type-yt" :
                                    Eval("ResourceType").ToString()=="Link" ? "resource-type-link"
                                    : "resource-type-file" %>">
                                    <span>
                                        <%# Eval("ResourceType").ToString()=="YouTube"
                                            ? "<i class='fab fa-youtube'></i> YouTube" :
                                            Eval("ResourceType").ToString()=="Link"
                                            ? "<i class='fas fa-external-link-alt'></i> Web Link"
                                            : "<i class='fas fa-file'></i> " + Eval("FileType") %>
                                    </span>
                                    <small>
                                        <%# Eval("UploadDate", "{0:MMM dd}" ) %>
                                    </small>
                                </div>

                                <%-- YouTube embed --%>
                                    <%# Eval("ResourceType").ToString()=="YouTube" ? "<iframe class='yt-embed' src='" +
                                        GetEmbedUrl(Eval("ResourceUrl").ToString())
                                        + "' allowfullscreen loading='lazy'></iframe>" : "" %>

                                        <div class="resource-body">
                                            <span class="badge badge-info mb-2">
                                                <%# Eval("ModuleCode") %>
                                            </span>
                                            <h5>
                                                <%# Eval("Title") %>
                                            </h5>
                                            <p class="text-muted small">
                                                <%# Eval("Description") %>
                                            </p>

                                            <div class="d-flex gap-2" style="gap:8px;">
                                                <%# GetActionButton(Eval("ResourceType").ToString(),
                                                    Eval("ResourceUrl"), Eval("FilePath"), Eval("ResourceId"),
                                                    Eval("Title").ToString()) %>

                                                    <button type="button"
                                                        class="btn btn-sm btn-outline-primary ask-ai-btn"
                                                        data-title='<%# Eval("Title") %>'
                                                        data-desc='<%# Eval("Description") %>'
                                                        data-type='<%# Eval("ResourceType") %>'
                                                        onclick="openAIFromBtn(this)"
                                                        title="Ask AI about this resource">
                                                        <i class="fas fa-robot"></i> Ask AI
                                                    </button>

                                                    <a href='<%# "Quizzes.aspx?res=" + Eval("ResourceId") %>'
                                                        class="btn btn-sm btn-outline-success">
                                                        <i class="fas fa-vial"></i> Quiz
                                                    </a>

                                                    <a href='<%# "Flashcards.aspx?res=" + Eval("ResourceId") %>'
                                                        class="btn btn-sm btn-outline-warning">
                                                        <i class="fas fa-layer-group"></i> cards
                                                    </a>
                                            </div>
                                        </div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>

        <asp:Panel ID="pnlNoResources" runat="server" Visible="false" CssClass="col-md-12 text-center py-5">
            <i class="fas fa-inbox fa-4x text-muted mb-3"></i>
            <h4 class="text-muted">No resources found.</h4>
            <p>Check back later or try a different search.</p>
        </asp:Panel>

        <%-- ── AI CHAT PANEL ── --%>
            <div id="ai-panel">
                <div id="ai-header">
                    <div>
                        <div style="font-weight:700;font-size:1rem;">🤖 AI Learning Assistant</div>
                        <span id="ai-context-label" style="font-size: 0.9rem; opacity: 0.9;">AI Tutor</span>
                    </div>
                    <div class="d-flex align-items-center">
                        <button type="button" onclick="clearChat()" title="Clear Chat"
                            style="background:none;border:none;color:#fff;font-size:0.9rem;margin-right:10px;opacity:0.7;">
                            <i class="fas fa-trash-alt"></i>
                        </button>
                        <button type="button" onclick="closeAI()"
                            style="background:none;border:none;color:#fff;font-size:1.3rem;">✕</button>
                    </div>
                </div>
                <div class="quick-btns" id="quickBtns">
                    <button class="quick-btn" onclick="sendQuick('Summarize this resource for me')">Summarize</button>
                    <button class="quick-btn" onclick="sendQuick('Give me key points to remember')">Key Points</button>
                    <button class="quick-btn" onclick="sendQuick('Explain this in simple terms')">Simplify</button>
                    <button class="quick-btn" onclick="sendQuick('Create 5 quiz questions about this topic')">Quiz
                        Me</button>
                </div>
                <div id="ai-messages">
                    <div class="msg-ai">👋 Hi! I'm your AI tutor. Click <strong>Ask AI</strong> on any resource and I'll
                        help you understand it!</div>
                </div>
                <div id="ai-input-area">
                    <input id="ai-input" type="text" placeholder="Ask anything about the resource..."
                        onkeydown="if(event.key==='Enter')sendMessage()" />
                    <button id="ai-send" onclick="sendMessage()"><i class="fas fa-paper-plane"></i></button>
                </div>
            </div>

            <button id="ai-fab" onclick="toggleAI()" title="AI Tutor">&#129302;</button>

    </asp:Content>

    <asp:Content ID="ScriptsSection" ContentPlaceHolderID="ScriptsContent" runat="server">
        <script>
            // ── AI Panel State ──
            var aiOpen = false;
            var currentContext = '';

            function toggleAI() { aiOpen ? closeAI() : document.getElementById('ai-panel').classList.add('open'); aiOpen = !aiOpen; }
            function closeAI() { document.getElementById('ai-panel').classList.remove('open'); aiOpen = false; }
            function clearChat() {
                document.getElementById('ai-messages').innerHTML = '<div class="msg-ai">👋 Chat cleared. Ask me anything!</div>';
            }

            // Called from data-attribute buttons in the Repeater
            function openAIFromBtn(btn) {
                var title = btn.getAttribute('data-title') || '';
                var desc = btn.getAttribute('data-desc') || '';
                var type = btn.getAttribute('data-type') || '';
                openAI(title, desc, type);
            }

            function openAI(title, description, type) {
                currentContext = 'Resource: "' + title + '". Type: ' + type + '. Description: ' + description;
                document.getElementById('ai-context-label').innerText = title;
                document.getElementById('ai-panel').classList.add('open');
                aiOpen = true;
                appendMessage('msg-ai', '📖 Loaded: <strong>' + title + '</strong>. What would you like to know?');
            }

            function sendQuick(q) { document.getElementById('ai-input').value = q; sendMessage(); }

            function sendMessage() {
                var input = document.getElementById('ai-input');
                var text = input.value.trim();
                if (!text) return;
                input.value = '';
                appendMessage('msg-user', text);
                callGemini(text);
            }

            function appendMessage(cls, html) {
                var msgs = document.getElementById('ai-messages');
                var div = document.createElement('div');
                div.className = cls;
                div.innerHTML = html;
                msgs.appendChild(div);
                msgs.scrollTop = msgs.scrollHeight;
                return div;
            }

            async function callGemini(userMessage) {
                var loading = appendMessage('msg-ai loading', '<i class="fas fa-spinner fa-spin"></i> Thinking...');
                
                var controller = new AbortController();
                var timeoutId = setTimeout(() => controller.abort(), 180000);

                try {
                    var response = await fetch('Resources.aspx/AskAITutor', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({
                            userMessage: userMessage,
                            context: currentContext
                        }),
                        signal: controller.signal
                    });
                    
                    clearTimeout(timeoutId);

                    var data = await response.json();
                    var reply = data.d; // ASP.NET WebMethods return data in the .d property

                    if (reply.startsWith('{') && reply.includes('"error"')) {
                       var errObj = JSON.parse(reply);
                       throw new Error(errObj.error);
                    }

                    loading.className = 'msg-ai';
                    // Convert markdown-style code blocks or bolding slightly for display
                    var formatted = reply
                        .replace(/\*\*(.*?)\*\*/g, '<strong>$1</strong>')
                        .replace(/\*(.*?)\*/g, '<em>$1</em>')
                        .replace(/\n/g, '<br>');

                    loading.innerHTML = formatted;
                } catch (err) {
                    loading.className = 'msg-ai';
                    var msg = err.message;
                    if (err.name === 'AbortError') msg = "The AI tutor is taking too long to respond. Please try again.";
                    loading.innerHTML = '❌ <strong>AI Error:</strong> ' + msg +
                        '<br><small class="text-muted">Tip: Check if your API key is correct and you have internet access.</small>';
                    console.error('AI Error:', err);
                }
            }
        </script>
    </asp:Content>