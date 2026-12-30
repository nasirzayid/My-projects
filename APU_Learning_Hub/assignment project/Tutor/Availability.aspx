<%@ Page Title="My Availability" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="Availability.aspx.cs" Inherits="assignment_project.Tutor.Availability" %>

    <asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="row mb-4 align-items-center">
            <div class="col-md-8">
                <h2><i class="fas fa-clock"></i> Manage My Availability</h2>
                <p class="text-muted mb-0">Set your weekly tutoring schedule so students can find you.</p>
            </div>
            <div class="col-md-4 text-right text-end">
                <a href="Dashboard.aspx" class="btn btn-outline-secondary">
                    <i class="fas fa-arrow-left"></i> Back to Dashboard
                </a>
            </div>
        </div>

        <div class="row">
            <!-- Add New Availability -->
            <div class="col-md-4">
                <div class="dashboard-card glass-card hover-lift">
                    <h4>Add New Slot</h4>
                    <div class="form-group">
                        <label>Day of Week</label>
                        <asp:DropDownList ID="ddlDay" runat="server" CssClass="form-control">
                            <asp:ListItem Text="Monday" Value="1"></asp:ListItem>
                            <asp:ListItem Text="Tuesday" Value="2"></asp:ListItem>
                            <asp:ListItem Text="Wednesday" Value="3"></asp:ListItem>
                            <asp:ListItem Text="Thursday" Value="4"></asp:ListItem>
                            <asp:ListItem Text="Friday" Value="5"></asp:ListItem>
                            <asp:ListItem Text="Saturday" Value="6"></asp:ListItem>
                            <asp:ListItem Text="Sunday" Value="0"></asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="form-group">
                        <label>Start Time</label>
                        <asp:TextBox ID="txtStart" runat="server" CssClass="form-control" TextMode="Time"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <label>End Time</label>
                        <asp:TextBox ID="txtEnd" runat="server" CssClass="form-control" TextMode="Time"></asp:TextBox>
                    </div>
                    <asp:Button ID="btnAdd" runat="server" Text="Add Slot" CssClass="btn btn-apu btn-block"
                        OnClick="btnAdd_Click" />
                    <asp:Label ID="lblAddStatus" runat="server" CssClass="mt-2 d-block"></asp:Label>
                </div>
            </div>

            <!-- Current Availability Grid -->
            <div class="col-md-8">
                <div class="dashboard-card glass-card hover-lift">
                    <h4>Current Schedule</h4>
                    <asp:GridView ID="gvAvailability" runat="server" AutoGenerateColumns="False"
                        CssClass="table table-hover" DataKeyNames="AvailabilityId"
                        OnRowDeleting="gvAvailability_RowDeleting">
                        <Columns>
                            <asp:TemplateField HeaderText="Day">
                                <ItemTemplate>
                                    <%# GetDayName((int)Eval("DayOfWeek")) %>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:BoundField DataField="StartTime" HeaderText="Start" DataFormatString="{0:hh\:mm}" />
                            <asp:BoundField DataField="EndTime" HeaderText="End" DataFormatString="{0:hh\:mm}" />
                            <asp:TemplateField HeaderText="Status">
                                <ItemTemplate>
                                    <span
                                        class='<%# (bool)Eval("IsActive") ? "badge badge-success" : "badge badge-secondary" %>'>
                                        <%# (bool)Eval("IsActive") ? "Active" : "Inactive" %>
                                    </span>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:CommandField ShowDeleteButton="True" DeleteText="Remove"
                                ControlStyle-CssClass="btn btn-sm btn-danger" />
                        </Columns>
                        <EmptyDataTemplate>
                            <div class="text-center py-4">
                                <p class="text-muted">You haven't added any availability slots yet.</p>
                            </div>
                        </EmptyDataTemplate>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </asp:Content>