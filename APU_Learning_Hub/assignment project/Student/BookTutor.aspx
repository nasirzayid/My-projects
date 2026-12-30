<%@ Page Title="Book a Tutor" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="BookTutor.aspx.cs" Inherits="assignment_project.Student.BookTutor" %>

    <asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="row mb-4">
            <div class="col-md-12">
                <a href="Dashboard.aspx" class="btn btn-outline-secondary mb-3">
                    <i class="fas fa-arrow-left"></i> Back to Dashboard
                </a>
                <h2><i class="fas fa-calendar-alt"></i> Book a Tutoring Session</h2>
                <p class="text-muted">Find a qualified tutor and schedule a session.</p>
            </div>
        </div>

        <div class="row">
            <!-- Tutor Selection -->
            <div class="col-md-4">
                <div class="dashboard-card">
                    <h4>1. Select a Tutor</h4>
                    <asp:DropDownList ID="ddlTutors" runat="server" CssClass="form-control mb-3" AutoPostBack="true"
                        OnSelectedIndexChanged="ddlTutors_SelectedIndexChanged">
                        <asp:ListItem Text="-- Select a Tutor --" Value=""></asp:ListItem>
                    </asp:DropDownList>

                    <asp:Panel ID="pnlTutorInfo" runat="server" Visible="false">
                        <hr />
                        <h5>Tutor Details</h5>
                        <p><strong>Name:</strong>
                            <asp:Label ID="lblTutorName" runat="server"></asp:Label>
                        </p>
                        <p><strong>Program:</strong>
                            <asp:Label ID="lblTutorProgram" runat="server"></asp:Label>
                        </p>
                        <div class="mt-3">
                            <h6>Available Slots:</h6>
                            <asp:GridView ID="gvAvailability" runat="server" AutoGenerateColumns="False"
                                CssClass="table table-sm table-striped">
                                <Columns>
                                    <asp:TemplateField HeaderText="Day">
                                        <ItemTemplate>
                                            <%# GetDayName((int)Eval("DayOfWeek")) %>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:BoundField DataField="StartTime" HeaderText="Start"
                                        DataFormatString="{0:hh\:mm}" />
                                    <asp:BoundField DataField="EndTime" HeaderText="End"
                                        DataFormatString="{0:hh\:mm}" />
                                </Columns>
                            </asp:GridView>
                        </div>
                    </asp:Panel>
                </div>
            </div>

            <!-- Booking Form -->
            <div class="col-md-8">
                <div class="dashboard-card">
                    <h4>2. Booking Details</h4>
                    <asp:ValidationSummary ID="vsBooking" runat="server" CssClass="alert alert-danger" />

                    <div class="form-group">
                        <label>Subject / Topic</label>
                        <asp:TextBox ID="txtSubject" runat="server" CssClass="form-control"
                            placeholder="What do you need help with?"></asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvSubject" runat="server" ControlToValidate="txtSubject"
                            ErrorMessage="Subject is required" CssClass="text-danger" Display="Dynamic">
                        </asp:RequiredFieldValidator>
                    </div>

                    <div class="row">
                        <div class="col-md-6">
                            <div class="form-group">
                                <label>Preferred Date</label>
                                <asp:TextBox ID="txtDate" runat="server" CssClass="form-control" TextMode="Date">
                                </asp:TextBox>
                                <asp:RequiredFieldValidator ID="rfvDate" runat="server" ControlToValidate="txtDate"
                                    ErrorMessage="Date is required" CssClass="text-danger" Display="Dynamic">
                                </asp:RequiredFieldValidator>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="form-group">
                                <label>Start Time</label>
                                <asp:TextBox ID="txtStartTime" runat="server" CssClass="form-control" TextMode="Time">
                                </asp:TextBox>
                                <asp:RequiredFieldValidator ID="rfvStart" runat="server"
                                    ControlToValidate="txtStartTime" ErrorMessage="Start time required"
                                    CssClass="text-danger" Display="Dynamic"></asp:RequiredFieldValidator>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="form-group">
                                <label>End Time</label>
                                <asp:TextBox ID="txtEndTime" runat="server" CssClass="form-control" TextMode="Time">
                                </asp:TextBox>
                                <asp:RequiredFieldValidator ID="rfvEnd" runat="server" ControlToValidate="txtEndTime"
                                    ErrorMessage="End time required" CssClass="text-danger" Display="Dynamic">
                                </asp:RequiredFieldValidator>
                            </div>
                        </div>
                    </div>

                    <div class="form-group">
                        <label>Additional Notes</label>
                        <asp:TextBox ID="txtNotes" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="3">
                        </asp:TextBox>
                    </div>

                    <asp:Button ID="btnBook" runat="server" Text="Confirm Booking Request"
                        CssClass="btn btn-apu btn-lg btn-block" OnClick="btnBook_Click" />

                    <asp:Label ID="lblBookingStatus" runat="server" CssClass="mt-3 d-block" Visible="false"></asp:Label>
                </div>
            </div>
        </div>
    </asp:Content>