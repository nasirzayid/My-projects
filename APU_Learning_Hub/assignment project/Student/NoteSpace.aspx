<%@ Page Title="AI NoteSpace" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" Async="true"
    CodeBehind="NoteSpace.aspx.cs" Inherits="assignment_project.Student.NoteSpace" %>

    <asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
        <style>
            .note-editor {
                background: rgba(255, 255, 255, 0.7);
                backdrop-filter: blur(10px);
                border-radius: 24px;
                border: 1px solid rgba(255, 255, 255, 0.3);
                box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
                height: 650px;
                display: flex;
                flex-direction: column;
                overflow: hidden;
            }

            .note-list {
                background: rgba(248, 249, 250, 0.5);
                border-right: 1px solid rgba(0, 0, 0, 0.05);
                height: 100%;
                overflow-y: auto;
            }

            .note-content {
                flex: 1;
                display: flex;
                flex-direction: column;
                padding: 30px;
                background: transparent;
                overflow-y: auto;
            }

            .note-item {
                padding: 18px 20px;
                margin: 8px 12px;
                border-radius: 12px;
                cursor: pointer;
                transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
                border: 1px solid transparent;
            }

            .note-item:hover {
                background: rgba(255, 255, 255, 0.8);
                transform: translateY(-2px);
                box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
            }

            .note-item.active {
                background: #fff;
                border: 1px solid rgba(0, 102, 204, 0.2);
                box-shadow: 0 4px 15px rgba(0, 102, 204, 0.1);
            }

            .note-item.active .note-title {
                color: #0066CC !important;
                font-weight: 700;
            }

            #txtContent {
                background: transparent;
                border: none;
                resize: none;
                font-size: 1.15rem;
                line-height: 1.7;
                padding: 15px 0;
                color: #2d3436;
            }

            #txtContent:focus {
                outline: none;
            }

            .ai-summary-box {
                background: linear-gradient(135deg, rgba(238, 247, 255, 0.9), rgba(212, 233, 255, 0.9));
                border-radius: 16px;
                padding: 24px;
                margin-top: 30px;
                margin-bottom: 20px;
                display: none;
                border-left: 6px solid #0066CC;
                box-shadow: 0 4px 15px rgba(0, 102, 204, 0.1);
            }
        </style>

        <div class="row mb-4">
            <div class="col-md-12">
                <a href="Dashboard.aspx" class="btn btn-outline-secondary mb-3">
                    <i class="fas fa-arrow-left"></i> Back to Dashboard
                </a>
                <h2><i class="fas fa-pen-nib text-primary"></i> AI NoteSpace</h2>
                <p class="text-muted">Capture your thoughts and let AI help you summarize your learning.</p>
            </div>
        </div>

        <div class="row">
            <div class="col-md-12">
                <div class="note-editor">
                    <div class="row no-gutters h-100" style="margin:0;">
                        <!-- Sidebar: Note List -->
                        <div class="col-md-3 note-list p-0">
                            <div class="p-3 border-bottom bg-white">
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <h6 class="mb-0 font-weight-bold">My Notes</h6>
                                    <asp:LinkButton ID="btnNewNote" runat="server" OnClick="btnNewNote_Click"
                                        CssClass="btn btn-sm btn-primary">
                                        <i class="fas fa-plus"></i> New
                                    </asp:LinkButton>
                                </div>
                                <div class="d-flex overflow-auto pb-1" style="gap: 5px;">
                                    <a href="NoteSpace.aspx?cat=All" class="btn btn-xs btn-outline-secondary py-0 px-2">All</a>
                                    <a href="NoteSpace.aspx?cat=Study" class="btn btn-xs btn-outline-secondary py-0 px-2">Study</a>
                                    <a href="NoteSpace.aspx?cat=Personal" class="btn btn-xs btn-outline-secondary py-0 px-2">Personal</a>
                                    <a href="NoteSpace.aspx?cat=Work" class="btn btn-xs btn-outline-secondary py-0 px-2">Work</a>
                                </div>
                            </div>
                            <asp:Repeater ID="rptNotes" runat="server">
                                <ItemTemplate>
                                    <a href='<%# "NoteSpace.aspx?id=" + Eval("NoteId") %>'
                                        class='<%# "note-item d-block text-decoration-none " + (Eval("NoteId").ToString() == Request.QueryString["id"] ? "active" : "") %>'>
                                        <div class="note-title font-weight-bold text-truncate text-dark mb-1">
                                            <%# Eval("Title") %>
                                        </div>
                                        <div class="small text-muted d-flex justify-content-between">
                                            <span><%# Eval("Category") %></span>
                                            <span><%# Convert.ToDateTime(Eval("LastUpdated")).ToString("MMM dd") %></span>
                                        </div>
                                    </a>
                                </ItemTemplate>
                            </asp:Repeater>
                            <asp:Panel ID="pnlNoNotes" runat="server" CssClass="text-center py-5 text-muted"
                                Visible="false">
                                <p class="small">No notes yet.</p>
                            </asp:Panel>
                        </div>

                        <!-- Main: Editor -->
                        <div class="col-md-9 note-content">
                            <asp:Panel ID="pnlEditor" runat="server" Visible="false"
                                CssClass="h-100 d-flex flex-column">
                                <div class="d-flex justify-content-between align-items-center mb-3">
                                    <div class="d-flex align-items-center flex-grow-1 mr-3">
                                        <asp:TextBox ID="txtTitle" runat="server"
                                            CssClass="form-control border-0 font-weight-bold" placeholder="Note Title..."
                                            style="font-size:1.5rem; background:transparent;"></asp:TextBox>
                                        <asp:DropDownList ID="ddlCategory" runat="server" CssClass="form-control form-control-sm ml-2" style="width:120px;">
                                            <asp:ListItem Value="General">General</asp:ListItem>
                                            <asp:ListItem Value="Study">Study</asp:ListItem>
                                            <asp:ListItem Value="Personal">Personal</asp:ListItem>
                                            <asp:ListItem Value="Work">Work</asp:ListItem>
                                        </asp:DropDownList>
                                    </div>
                                    <div class="btn-group">
                                        <button type="button" class="btn btn-outline-info btn-sm" onclick="summarizeNotes()">
                                            <i class="fas fa-robot"></i> AI Summarize
                                        </button>
                                        <div class="ml-2 d-flex align-items-center">
                                            <input type="file" id="fileVideo" style="display:none;" onchange="startTranscription()" />
                                            <button type="button" id="btnTranscribe" class="btn btn-outline-secondary btn-sm" onclick="document.getElementById('fileVideo').click()">
                                                <i class="fas fa-file-video"></i> Transcribe File
                                            </button>
                                        </div>
                                        <asp:Button ID="btnSave" runat="server" Text="Save Changes" OnClick="btnSave_Click" CssClass="btn btn-success btn-sm ml-2" />
                                        <asp:LinkButton ID="btnDelete" runat="server" OnClick="btnDelete_Click"
                                            CssClass="btn btn-outline-danger btn-sm ml-2"
                                            OnClientClick="return confirm('Delete this note permanent?');">
                                            <i class="fas fa-trash"></i>
                                        </asp:LinkButton>
                                    </div>
                                </div>

                                <asp:TextBox ID="txtContent" runat="server" TextMode="MultiLine" Rows="15"
                                    placeholder="Start typing your study notes here..." CssClass="form-control border-0"
                                    style="flex:1; resize:none; font-size:1.1rem; line-height:1.6;"></asp:TextBox>

                                <div id="ai-summary" class="ai-summary-box">
                                    <h6 class="font-weight-bold mb-2 text-primary d-flex justify-content-between">
                                        <span><i class="fas fa-sparkles"></i> AI Insight</span>
                                        <button type="button" class="btn btn-xs btn-link p-0 text-primary" onclick="appendSummary()">
                                            <i class="fas fa-plus-circle"></i> Append to Note
                                        </button>
                                    </h6>
                                    <div id="summary-text" class="small"></div>
                                </div>
                            </asp:Panel>

                            <asp:Panel ID="pnlSelectNote" runat="server"
                                CssClass="h-100 d-flex align-items-center justify-content-center text-muted">
                                <div class="text-center">
                                    <i class="fas fa-edit fa-4x mb-3 opacity-25"></i>
                                    <h4>Select a note to read or create a new one.</h4>
                                </div>
                            </asp:Panel>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <script>
            async function summarizeNotes() {
                const content = document.getElementById('<%= txtContent.ClientID %>').value;
                if (!content || content.trim().length < 20) {
                    alert("Please write a bit more before summarizing.");
                    return;
                }

                const summaryBox = document.getElementById('ai-summary');
                const summaryText = document.getElementById('summary-text');

                summaryBox.style.display = 'block';
                summaryText.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Analyzing...';
                summaryBox.scrollIntoView({ behavior: 'smooth' });

                try {
                    const response = await fetch('<%= ResolveUrl("~/Student/NoteSpace.aspx/SummarizeNotes") %>', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json; charset=utf-8' },
                        body: JSON.stringify({ content: content })
                    });

                    const data = await response.json();

                    if (!data || typeof data.d === "undefined") {
                        throw new Error("Invalid response from server.");
                    }

                    const result = data.d;

                    if (result.startsWith('{') && result.includes('"error"')) {
                        const errObj = JSON.parse(result);
                        throw new Error(errObj.error);
                    }

                    summaryText.innerHTML = result.replace(/\n/g, '<br>');
                    summaryBox.scrollIntoView({ behavior: 'smooth' });
                } catch (err) {
                    summaryText.innerHTML = '<span class="text-danger">AI Error: ' + err.message + '</span>';
                    console.error(err);
                }
            }

            function startTranscription() {
                const file = document.getElementById('fileVideo').files[0];
                if (!file) {
                    alert("Please select a video file.");
                    return;
                }

                const summaryBox = document.getElementById('ai-summary');
                const summaryText = document.getElementById('summary-text');
                const btn = document.getElementById('btnTranscribe');

                summaryBox.style.display = 'block';
                summaryText.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Transcribing...';
                btn.disabled = true;

                PageMethods.TranscribeVideo(file.name,
                    function (res) {
                        summaryText.innerHTML = res.replace(/\n/g, '<br>');
                        document.getElementById('<%= txtContent.ClientID %>').value += "\n\n" + res;
                        btn.disabled = false;
                    },
                    function (err) {
                        summaryText.innerHTML = '<span class="text-danger">Transcription Error: ' + err.get_message() + '</span>';
                        btn.disabled = false;
                    }
                );
            }

            function appendSummary() {
                const summaryText = document.getElementById('summary-text').innerText;
                const noteContent = document.getElementById('<%= txtContent.ClientID %>');
                noteContent.value += "\n\n--- AI INSIGHT ---\n" + summaryText;
                alert("Added insight to the bottom of your note. Please click 'Save Changes' to keep it!");
            }
        </script>
    </asp:Content>