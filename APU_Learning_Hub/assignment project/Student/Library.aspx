<%@ Page Title="Digital Library" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Library.aspx.cs" Inherits="assignment_project.Student.Library" Async="true" %>
<%@ Import Namespace="System.Web" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        .book-card {
            border-radius: 20px;
            overflow: hidden;
            transition: all 0.3s;
            height: 100%;
        }
        .book-cover { height: 280px; object-fit: cover; width: 100%; background: #f0f0f0; }
        .shelf-badge { position: absolute; top: 10px; right: 10px; }
        .progress-container { height: 10px; border-radius: 5px; background: #eee; margin-top: 10px; }
        .progress-bar-custom { height: 100%; border-radius: 5px; transition: width 0.5s; }
    </style>

    <div class="row mb-4">
        <div class="col-md-12">
            <a href="Dashboard.aspx" class="btn btn-outline-secondary mb-3"><i class="fas fa-arrow-left"></i> Back to Dashboard</a>
            <div class="d-flex justify-content-between align-items-center">
                <h2><i class="fas fa-book-open text-primary"></i> Digital Library</h2>
                <div class="input-group w-50">
                    <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" placeholder="Search by Title, Author or ISBN..."></asp:TextBox>
                    <div class="input-group-append">
                        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-primary" OnClick="btnSearch_Click" />
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- My Bookshelf Section -->
    <div class="row mb-5">
        <div class="col-md-12">
            <h4 class="mb-4">My Reading Bookshelf</h4>
            <div class="row">
                <asp:Repeater ID="rptBookshelf" runat="server" OnItemCommand="rptBookshelf_ItemCommand" OnItemDataBound="rptBookshelf_ItemDataBound">
                    <ItemTemplate>
                        <div class="col-md-3 mb-4">
                            <div class="card book-card glass-card hover-lift border-0">
                                <img src='<%# "https://covers.openlibrary.org/b/id/" + Eval("CoverId") + "-M.jpg" %>' class="book-cover" alt="Cover" />
                                <span class='<%# "badge shelf-badge " + Eval("StatusBadge") %>'><%# Eval("Status") %></span>
                                <div class="card-body">
                                    <h6 class="card-title text-truncate mb-0" title='<%# Eval("BookTitle") %>'><%# Eval("BookTitle") %></h6>
                                    <p class="small text-muted mb-2"><%# Eval("Author") %></p>
                                    
                                    <div class="small d-flex justify-content-between align-items-center mb-1">
                                        <span>Progress</span>
                                        <span class="font-weight-bold"><%# Eval("Progress") %>%</span>
                                    </div>
                                    <div class="progress-container">
                                        <div id="divProgressBar" runat="server" class="progress-bar-custom bg-success"></div>
                                    </div>

                                    <div class="mt-3 btn-group w-100">
                                        <asp:LinkButton ID="btnUpdate" runat="server" CommandName="Update" CommandArgument='<%# Eval("ShelfId") %>' CssClass="btn btn-sm btn-outline-primary">Update</asp:LinkButton>
                                        <asp:LinkButton ID="btnRemove" runat="server" CommandName="Remove" CommandArgument='<%# Eval("ShelfId") %>' CssClass="btn btn-sm btn-outline-danger" OnClientClick="return confirm('Remove from bookshelf?');">Remove</asp:LinkButton>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                    <FooterTemplate>
                        <asp:PlaceHolder runat="server" Visible='<%# ((Repeater)Container.NamingContainer).Items.Count == 0 %>'>
                            <div class="col-12 text-center py-5 text-muted bg-light rounded">
                                <i class="fas fa-bookmark fa-3x mb-3"></i>
                                <p>Your bookshelf is empty. Search and add books to track your reading!</p>
                            </div>
                        </asp:PlaceHolder>
                    </FooterTemplate>
                </asp:Repeater>
            </div>
        </div>
    </div>

    <!-- Search Results Section -->
    <asp:Panel ID="pnlSearchResults" runat="server" Visible="false">
        <h4 class="mb-4">Search Results</h4>
        <div class="row">
            <asp:Repeater ID="rptSearchResults" runat="server" OnItemCommand="rptSearchResults_ItemCommand">
                <ItemTemplate>
                    <div class="col-md-2 mb-4">
                        <div class="card glass-card hover-lift h-100 border-0 shadow-sm">
                            <img src='<%# "https://covers.openlibrary.org/b/id/" + Eval("cover_i") + "-M.jpg" %>' class="card-img-top" style="height:200px; object-fit:cover;" alt="Cover" 
                                 onerror="this.src='https://via.placeholder.com/150x200?text=No+Cover'"/>
                            <div class="card-body p-2">
                                <h6 class="small font-weight-bold mb-1 text-truncate" title='<%# Eval("title") %>'><%# Eval("title") %></h6>
                                <p class="x-small text-muted mb-1 text-truncate"><%# Eval("author_display") %></p>
                                <div class="btn-group w-100">
                                    <asp:Button ID="btnAdd" runat="server" Text="Add" CommandName="Add" 
                                                CommandArgument='<%# Eval("title") + "|" + Eval("first_author") + "|" + Eval("cover_i") %>' 
                                                CssClass="btn btn-xs btn-primary py-1 px-1" style="font-size:0.65rem;" />
                                    <asp:Button ID="btnRead" runat="server" Text="Read" CommandName="Read" 
                                                Visible='<%# Eval("ia_id") != null %>'
                                                CommandArgument='<%# Eval("ia_id") %>' 
                                                CssClass="btn btn-xs btn-outline-success py-1 px-1" style="font-size:0.65rem;" />
                                </div>
                            </div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </asp:Panel>

    <!-- Reading Panel -->
    <asp:Panel ID="pnlReader" runat="server" Visible="false" style="position:fixed; top:0; left:0; width:100%; height:100%; background:rgba(0,0,0,0.9); z-index:10000; display:flex; flex-direction:column;">
        <div class="p-3 d-flex justify-content-between align-items-center text-white">
            <h5 class="mb-0">Virtual Reader</h5>
            <asp:LinkButton ID="btnCloseReader" runat="server" OnClick="btnCloseReader_Click" CssClass="text-white h4 mb-0"><i class="fas fa-times"></i></asp:LinkButton>
        </div>
        <div style="flex:1; border:none;">
            <iframe id="ifrReader" runat="server" style="width:100%; height:100%; border:none;" src="about:blank"></iframe>
        </div>
    </asp:Panel>

    <!-- Update Progress Modal (Simple Panel) -->
    <asp:Panel ID="pnlUpdateModal" runat="server" Visible="false" style="position:fixed; top:0; left:0; width:100%; height:100%; background:rgba(0,0,0,0.5); z-index:9999; display:flex; align-items:center; justify-content:center;">
        <div class="card shadow" style="width:400px;">
            <div class="card-header font-weight-bold">Update Reading Progress</div>
            <div class="card-body">
                <asp:HiddenField ID="hdnSelectedShelfId" runat="server" />
                <div class="form-group">
                    <label>Status</label>
                    <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-control mb-3">
                        <asp:ListItem>Want to Read</asp:ListItem>
                        <asp:ListItem>Reading</asp:ListItem>
                        <asp:ListItem>Completed</asp:ListItem>
                    </asp:DropDownList>
                    <label>Progress (%)</label>
                    <asp:TextBox ID="txtProgress" runat="server" TextMode="Number" CssClass="form-control" min="0" max="100"></asp:TextBox>
                </div>
                <div class="text-right mt-3">
                    <asp:Button ID="btnCancel" runat="server" Text="Cancel" OnClick="btnCancel_Click" CssClass="btn btn-secondary" />
                    <asp:Button ID="btnSaveProgress" runat="server" Text="Save" OnClick="btnSaveProgress_Click" CssClass="btn btn-primary" />
                </div>
            </div>
        </div>
    </asp:Panel>
</asp:Content>
