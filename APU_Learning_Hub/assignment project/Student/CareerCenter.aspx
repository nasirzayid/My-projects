<%@ Page Title="Career Center" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="CareerCenter.aspx.cs" Inherits="assignment_project.Student.CareerCenter" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="row mb-4">
        <div class="col-md-12">
            <a href="Dashboard.aspx" class="btn btn-outline-secondary mb-3"><i class="fas fa-arrow-left"></i> Back to Dashboard</a>
            <h2><i class="fas fa-briefcase text-primary"></i> APU Career Success Center</h2>
            <p class="text-muted">Prepare for your future with our curated resources and guidance.</p>
        </div>
    </div>

    <div class="row mb-5 mt-4">
        <div class="col-md-12">
            <div class="card shadow-sm border-0">
                <div class="card-body p-4">
                    <div class="row align-items-center">
                        <div class="col-md-6 mb-3 mb-md-0">
                            <div class="input-group">
                                <div class="input-group-prepend">
                                    <span class="input-group-text bg-white border-right-0"><i class="fas fa-search text-muted"></i></span>
                                </div>
                                <input type="text" id="careerSearch" class="form-control border-left-0" placeholder="Search resources, providers, or skills..." onkeyup="filterResources()">
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="d-flex flex-wrap justify-content-md-end" id="categoryFilters">
                                <button type="button" class="btn btn-sm btn-outline-primary m-1 active" onclick="setCategory('All', this)">All</button>
                                <button type="button" class="btn btn-sm btn-outline-primary m-1" onclick="setCategory('Cloud', this)">Cloud</button>
                                <button type="button" class="btn btn-sm btn-outline-primary m-1" onclick="setCategory('Development', this)">Development</button>
                                <button type="button" class="btn btn-sm btn-outline-primary m-1" onclick="setCategory('Data/AI', this)">Data / AI</button>
                                <button type="button" class="btn btn-sm btn-outline-primary m-1" onclick="setCategory('Cyber', this)">Cyber</button>
                                <button type="button" class="btn btn-sm btn-outline-primary m-1" onclick="setCategory('Technical', this)">Technical</button>
                                <button type="button" class="btn btn-sm btn-outline-primary m-1" onclick="setCategory('Career', this)">Career</button>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="row" id="resourceContainer" style="display: flex; flex-wrap: wrap;">
        <asp:Repeater ID="rptResources" runat="server">
            <ItemTemplate>
                <div class="col-md-4 mb-4 resource-item"
                     data-category='<%# Eval("Category") %>'
                     data-search='<%# Eval("SearchData") %>'>
                    <div class="card glass-card hover-lift h-100 border-0">
                        <div class="card-body p-4 d-flex flex-column">
                            <div class="d-flex justify-content-between align-items-start mb-3">
                                <div class="icon-box text-primary" style="font-size: 2rem;">
                                    <i class='<%# Eval("Icon") %>'></i>
                                </div>
                                <span class="badge-premium"><%# Eval("Badge") %></span>
                            </div>
                            <h5 class="card-title font-weight-bold"><%# Eval("Title") %></h5>
                            <p class="text-muted small mb-2"><i class="fas fa-building mr-1"></i> <%# Eval("Provider") %></p>
                            <p class="card-text text-secondary mb-4" style="flex-grow: 1;"><%# Eval("Description") %></p>
                            <div class="mt-auto">
                                <a href='<%# Eval("Link") %>' target="_blank" class="btn btn-apu btn-block">
                                    Launch Resource <i class="fas fa-external-link-alt ml-1"></i>
                                </a>
                            </div>
                        </div>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>

    <div id="noResults" class="text-center py-5" style="display:none;">
        <i class="fas fa-search fa-4x text-muted mb-3"></i>
        <h4>No resources found matching your criteria.</h4>
        <button type="button" class="btn btn-primary" onclick="resetFilters()">Clear Filters</button>
    </div>

    <script>
        let currentCategory = 'All';

        function setCategory(cat, btn) {
            currentCategory = cat;
            
            // Update UI
            document.querySelectorAll('#categoryFilters button').forEach(b => b.classList.remove('active'));
            if (btn) btn.classList.add('active');
            
            filterResources();
        }

        function filterResources() {
            const searchText = document.getElementById('careerSearch').value.toLowerCase();
            const items = document.querySelectorAll('.resource-item');
            let visibleCount = 0;

            items.forEach(item => {
                const category = item.getAttribute('data-category');
                const searchData = item.getAttribute('data-search');
                
                const matchesCategory = (currentCategory === 'All' || category === currentCategory);
                const matchesSearch = searchData.includes(searchText);

                if (matchesCategory && matchesSearch) {
                    item.style.display = 'block';
                    visibleCount++;
                } else {
                    item.style.display = 'none';
                }
            });

            document.getElementById('noResults').style.display = (visibleCount === 0) ? 'block' : 'none';
        }
    </script>
</asp:Content>
