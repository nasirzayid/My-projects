using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.Services;
using System.Web.Script.Services;
using assignment_project.DAL;

namespace assignment_project.Tutor
{
    public partial class MeetingRoom : Page
    {
        public string BookingId { get; set; }
        public string MeetingId { get; set; }
        public string PeerId { get; set; }
        public string OtherUserId { get; set; }
        public string OtherUserName { get; set; }
        public string SessionEndTime { get; set; }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null)
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                if (Request.QueryString["id"] == null)
                {
                    Response.Redirect("Dashboard.aspx");
                    return;
                }
                LoadMeetingDetails();
            }
        }

        private void LoadMeetingDetails()
        {
            if (Request.QueryString["id"] != null)
            {
                BookingId = Request.QueryString["id"];
                int userId = Convert.ToInt32(Session["UserId"]);

                string query = @"SELECT b.*, u.FullName as OtherParty, u.UserId as OtherId 
                               FROM Bookings b 
                               INNER JOIN Users u ON b.StudentId = u.UserId
                               WHERE b.BookingId = @Id AND b.TutorId = @MyId";
                
                SqlParameter[] pars = {
                    new SqlParameter("@Id", BookingId),
                    new SqlParameter("@MyId", userId)
                };

                DataTable dt = DatabaseHelper.ExecuteQuery(query, pars);
                if (dt.Rows.Count > 0)
                {
                    DataRow row = dt.Rows[0];
                    ltlSubject.Text = row["Subject"].ToString();
                    ltlParticipant.Text = row["OtherParty"].ToString();
                    
                    OtherUserId = row["OtherId"].ToString();
                    OtherUserName = row["OtherParty"].ToString();
                    
                    MeetingId = row["MeetingId"]?.ToString();
                    if (string.IsNullOrEmpty(MeetingId))
                    {
                        MeetingId = "MTG-" + BookingId + "-" + Guid.NewGuid().ToString().Substring(0, 8);
                        // Force save immediately so student can see it
                        DatabaseHelper.ExecuteNonQuery("UPDATE Bookings SET MeetingId = @MId WHERE BookingId = @Bid", 
                            new SqlParameter[] { 
                                new SqlParameter("@MId", MeetingId),
                                new SqlParameter("@Bid", BookingId) 
                            });
                    }

                    PeerId = "TUTOR-" + userId;
                    
                    DateTime sessionStart = Convert.ToDateTime(row["BookingDate"]);
                    SessionEndTime = sessionStart.AddHours(1).ToString("yyyy-MM-ddTHH:mm:ss");
                }
                else
                {
                    Response.Redirect("Dashboard.aspx");
                }
            }
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static bool UpdateMeetingId(int bookingId, string meetingId)
        {
            try
            {
                if (System.Web.HttpContext.Current.Session["UserId"] == null) return false;
                int userId = Convert.ToInt32(System.Web.HttpContext.Current.Session["UserId"]);

                string query = "UPDATE Bookings SET MeetingId = @MId WHERE BookingId = @Bid AND TutorId = @Tid";
                DatabaseHelper.ExecuteNonQuery(query, new SqlParameter[] {
                    new SqlParameter("@MId", meetingId),
                    new SqlParameter("@Bid", bookingId),
                    new SqlParameter("@Tid", userId)
                });
                return true;
            }
            catch { return false; }
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static bool SaveRecording(int bookingId, string recordingUrl)
        {
            try
            {
                if (System.Web.HttpContext.Current.Session["UserId"] == null) return false;
                int userId = Convert.ToInt32(System.Web.HttpContext.Current.Session["UserId"]);
                
                string query = "UPDATE Bookings SET Notes = ISNULL(Notes, '') + @Note WHERE BookingId = @Bid AND TutorId = @Tid";
                DatabaseHelper.ExecuteNonQuery(query, new SqlParameter[] {
                    new SqlParameter("@Note", "\n[Tutor Recording: " + recordingUrl + " @ " + DateTime.Now.ToString("HH:mm") + "]"),
                    new SqlParameter("@Bid", bookingId),
                    new SqlParameter("@Tid", userId)
                });
                return true;
            }
            catch { return false; }
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static bool EndMeeting(int bookingId, string summary)
        {
            try
            {
                if (System.Web.HttpContext.Current.Session["UserId"] == null) return false;
                int userId = Convert.ToInt32(System.Web.HttpContext.Current.Session["UserId"]);

                string query = "UPDATE Bookings SET Status = 'Completed', Notes = ISNULL(Notes, '') + @Summary, CompletedAt = GETDATE(), MeetingId = NULL WHERE BookingId = @Bid AND TutorId = @Tid";
                DatabaseHelper.ExecuteNonQuery(query, new SqlParameter[] {
                    new SqlParameter("@Summary", "\n[Tutor Session Summary: " + summary + "]"),
                    new SqlParameter("@Bid", bookingId),
                    new SqlParameter("@Tid", userId)
                });
                return true;
            }
            catch { return false; }
        }
    }
}
