<%@ Page Title="Monitor Resources" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ResourceMonitor.aspx.cs" Inherits="assignment_project.Admin.ResourceMonitor" %>

    <asp:Content ID="HeadContent" ContentPlaceHolderID="HeadContent" runat="server">
        <style>
            .resource-type-section {
                display: none;
            }

            .resource-card {
                border-left: 4px solid #0066CC;
                transition: all .2s;
            }

            .resource-card:hover {
                transform: translateX(4px);
            }

            .type-badge-YouTube {
                background: #FF0000;
                color: #fff;
            }

            .type-badge-File {
                background: #0066CC;
                color: #fff;
            }

            .type-badge-Link {
                background: #28a745;
                color: #fff;
            }

            .admin-panel {
                background: #fff;
                border-radius: 12px;
                padding: 24px;
                box-shadow: 0 2px 12px rgba(0, 0, 0, .08);
                margin-bottom: 24px;
            }
        </style>
    </asp:Content>

    <asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">

        <div class="row mb-3">
            <div class="col-md-12">
                <a href="Dashboard.aspx" class="btn btn-outline-secondary mb-3">
                    <i class="fas fa-arrow-left"></i> Back to Dashboard
                </a>
                <h2><i class="fas fa-folder-open text-success"></i> Monitor Resources</h2>
                <p class="text-muted">Add and manage all learning resources for students.</p>
            </div>
        </div>

        <asp:Label ID="lblStatus" runat="server" Visible="false" CssClass="alert d-block mb-3"
            EnableViewState="false" />

        <%-- ─── ADD RESOURCE PANEL ─── --%>
            <div class="admin-panel">
                <h4><i class="fas fa-plus-circle text-success"></i> Add New Resource</h4>
                <hr />
                <div class="row">
                    <div class="col-md-6">
                        <div class="form-group">
                            <label>Title *</label>
                            <asp:TextBox ID="txtTitle" runat="server" CssClass="form-control"
                                placeholder="e.g. Introduction to Data Structures" />
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="form-group">
                            <label>Category</label>
                            <asp:DropDownList ID="ddlCategory" runat="server" CssClass="form-control">
                                <asp:ListItem Value="CS">Computer Science (CS)</asp:ListItem>
                                <asp:ListItem Value="Math">Mathematics (Math)</asp:ListItem>
                                <asp:ListItem Value="Physics">Physics</asp:ListItem>
                                <asp:ListItem Value="Other">Other</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="form-group">
                            <label>Module Code</label>
                            <asp:TextBox ID="txtModuleCode" runat="server" CssClass="form-control"
                                placeholder="e.g. CT098-3-2" />
                        </div>
                    </div>
                </div>
                <div class="row">
                    <div class="col-md-12">
                        <div class="form-group">
                            <label>Description</label>
                            <asp:TextBox ID="txtDescription" runat="server" CssClass="form-control" TextMode="MultiLine"
                                Rows="2" placeholder="Brief description of this resource..." />
                        </div>
                    </div>
                </div>
                <div class="row">
                    <div class="col-md-4">
                        <div class="form-group">
                            <label>Resource Type *</label>
                            <asp:DropDownList ID="ddlResourceType" runat="server" CssClass="form-control"
                                onchange="toggleResourceType(this.value)">
                                <asp:ListItem Value="File">📁 File Upload (PDF, DOC, PPT, etc.)</asp:ListItem>
                                <asp:ListItem Value="YouTube">▶ YouTube Video</asp:ListItem>
                                <asp:ListItem Value="Link">🔗 Web Link</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>
                    <%-- File Upload --%>
                        <div class="col-md-8" id="sectionFile">
                            <div class="form-group">
                                <label>Upload File</label>
                                <asp:FileUpload ID="fuResource" runat="server" CssClass="form-control-file" />
                                <small class="text-muted">Accepted: PDF, DOC, DOCX, PPT, PPTX, XLS, XLSX, ZIP, PNG, JPG
                                    (max 50MB)</small>
                            </div>
                        </div>
                        <%-- YouTube / Link URL --%>
                            <div class="col-md-8" id="sectionUrl" style="display:none;">
                                <div class="form-group">
                                    <label id="lblUrl">URL</label>
                                    <asp:TextBox ID="txtResourceUrl" runat="server" CssClass="form-control"
                                        placeholder="https://..." />
                                    <small class="text-muted" id="urlHint">For YouTube: paste the full watch URL or
                                        embed URL</small>
                                </div>
                            </div>
                </div>
                <asp:Button ID="btnAddResource" runat="server" Text="Add Resource" CssClass="btn btn-success btn-lg"
                    OnClick="btnAddResource_Click" />
            </div>

            <%-- ─── RESOURCE LIST ─── --%>
                <div class="admin-panel">
                    <h4><i class="fas fa-list text-primary"></i> All Resources
                        <span class="badge badge-primary" style="font-size:.75rem;">
                            <asp:Label ID="lblCount" runat="server" Text="0" />
                        </span>
                    </h4>
                    <hr />
                    <div class="table-responsive">
                        <table class="table table-hover">
                            <thead class="thead-light">
                                <tr>
                                    <th>Type</th>
                                    <th>Title</th>
                                    <th>Category</th>
                                    <th>Module</th>
                                    <th>Added</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater ID="rptResources" runat="server">
                                    <ItemTemplate>
                                        <tr class="resource-card">
                                            <td>
                                                <span class="badge type-badge-<%# Eval(" ResourceType") %>">
                                                    <%# Eval("ResourceType").ToString()=="YouTube" ? "▶ YouTube" :
                                                        Eval("ResourceType").ToString()=="Link" ? "🔗 Link" : "📁 File"
                                                        %>
                                                </span>
                                            </td>
                                            <td><strong>
                                                    <%# Eval("Title") %>
                                                </strong><br />
                                                <small class="text-muted">
                                                    <%# Eval("Description") !=DBNull.Value ?
                                                        Server.HtmlEncode(Eval("Description").ToString().Length> 60 ?
                                                        Eval("Description").ToString().Substring(0,60) + "..." :
                                                        Eval("Description").ToString()) : "" %>
                                                </small>
                                            </td>
                                            <td><span class="badge badge-secondary">
                                                    <%# Eval("Category") %>
                                                </span></td>
                                            <td>
                                                <%# Eval("ModuleCode") %>
                                            </td>
                                            <td><small>
                                                    <%# Eval("UploadDate", "{0:MMM dd, yyyy}" ) %>
                                                </small></td>
                                            <td>
                                                <asp:LinkButton ID="btnDelete" runat="server" CommandName="Delete"
                                                    CommandArgument='<%# Eval("ResourceId") %>'
                                                    OnCommand="btnDeleteResource_Command"
                                                    CssClass="btn btn-sm btn-outline-danger"
                                                    OnClientClick="return confirm('Delete this resource permanently?');">
                                                    <i class="fas fa-trash"></i> Delete
                                                </asp:LinkButton>
                                            </td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>
                        <asp:Label ID="lblNoResources" runat="server" Visible="false"
                            CssClass="text-center text-muted d-block py-4">
                            <i class="fas fa-inbox fa-2x mb-2"></i><br />No resources added yet. Add your first resource
                            above!
                        </asp:Label>
                    </div>
                </div>

    </asp:Content>

    <asp:Content ID="ScriptsSection" ContentPlaceHolderID="ScriptsContent" runat="server">
        <script>
            function toggleResourceType(type) {
                document.getElementById('sectionFile').style.display = (type === 'File') ? '' : 'none';
                document.getElementById('sectionUrl').style.display = (type !== 'File') ? '' : 'none';
                document.getElementById('lblUrl').innerText = type === 'YouTube' ? 'YouTube URL' : 'Web Link URL';
                document.getElementById('urlHint').innerText = type === 'YouTube'
                    ? 'Paste the full YouTube watch URL: https://www.youtube.com/watch?v=...'
                    : 'Paste the full web address: https://...';
            }
        </script>
    </asp:Content>