using System;
using System.Data;
using System.Data.SqlClient;
using assignment_project.DAL;

namespace assignment_project.BLL
{
    public class BookingManager
    {
        // Create new booking
        public static bool CreateBooking(int studentId, int tutorId, string subject, 
            DateTime bookingDate, TimeSpan startTime, TimeSpan endTime, string notes)
        {
            string query = @"INSERT INTO Bookings (StudentId, TutorId, Subject, BookingDate, 
                           StartTime, EndTime, Status, Notes, CreatedAt) 
                           VALUES (@StudentId, @TutorId, @Subject, @BookingDate, 
                           @StartTime, @EndTime, 'Pending', @Notes, GETDATE())";
            
            SqlParameter[] parameters = new SqlParameter[]
            {
                new SqlParameter("@StudentId", studentId),
                new SqlParameter("@TutorId", tutorId),
                new SqlParameter("@Subject", subject),
                new SqlParameter("@BookingDate", bookingDate),
                new SqlParameter("@StartTime", startTime),
                new SqlParameter("@EndTime", endTime),
                new SqlParameter("@Notes", notes ?? (object)DBNull.Value)
            };
            
            return DatabaseHelper.ExecuteNonQuery(query, parameters) > 0;
        }

        // Get bookings for student
        public static DataTable GetStudentBookings(int studentId)
        {
            string query = @"SELECT b.*, u.FullName as TutorName 
                           FROM Bookings b 
                           INNER JOIN Users u ON b.TutorId = u.UserId 
                           WHERE b.StudentId = @StudentId 
                           ORDER BY b.BookingDate DESC, b.StartTime DESC";
            
            SqlParameter[] parameters = new SqlParameter[]
            {
                new SqlParameter("@StudentId", studentId)
            };
            
            return DatabaseHelper.ExecuteQuery(query, parameters);
        }

        // Get pending bookings for tutor
        public static DataTable GetTutorPendingBookings(int tutorId)
        {
            string query = @"SELECT b.*, u.FullName as StudentName, u.Program 
                           FROM Bookings b 
                           INNER JOIN Users u ON b.StudentId = u.UserId 
                           WHERE b.TutorId = @TutorId AND b.Status = 'Pending'
                           ORDER BY b.BookingDate";
            
            SqlParameter[] parameters = new SqlParameter[]
            {
                new SqlParameter("@TutorId", tutorId)
            };
            
            return DatabaseHelper.ExecuteQuery(query, parameters);
        }

        // Get accepted (upcoming) bookings for tutor
        public static DataTable GetTutorAcceptedBookings(int tutorId)
        {
            string query = @"SELECT b.*, u.FullName as StudentName, u.Program 
                           FROM Bookings b 
                           INNER JOIN Users u ON b.StudentId = u.UserId 
                           WHERE b.TutorId = @TutorId AND b.Status = 'Accepted'
                           ORDER BY b.BookingDate, b.StartTime";
            
            SqlParameter[] parameters = new SqlParameter[]
            {
                new SqlParameter("@TutorId", tutorId)
            };
            
            return DatabaseHelper.ExecuteQuery(query, parameters);
        }

        // Update booking status
        public static bool UpdateBookingStatus(int bookingId, string status, int? tutorId = null)
        {
            string query = "UPDATE Bookings SET Status = @Status";
            
            if (status == "Completed")
                query += ", CompletedAt = GETDATE()";
            
            query += " WHERE BookingId = @BookingId";
            
            if (tutorId.HasValue)
                query += " AND TutorId = @TutorId";
            
            SqlParameter[] parameters = new SqlParameter[]
            {
                new SqlParameter("@Status", status),
                new SqlParameter("@BookingId", bookingId)
            };
            
            if (tutorId.HasValue)
                parameters = new SqlParameter[]
                {
                    new SqlParameter("@Status", status),
                    new SqlParameter("@BookingId", bookingId),
                    new SqlParameter("@TutorId", tutorId.Value)
                };
            
            return DatabaseHelper.ExecuteNonQuery(query, parameters) > 0;
        }

        // Calculate tutor hours
        public static double GetTutorCompletedHours(int tutorId)
        {
            string query = @"SELECT ISNULL(SUM(DATEDIFF(MINUTE, StartTime, EndTime))/60.0, 0.0) 
                           FROM Bookings 
                           WHERE TutorId = @TutorId AND Status = 'Completed'";
            
            SqlParameter[] parameters = new SqlParameter[]
            {
                new SqlParameter("@TutorId", tutorId)
            };
            
            object result = DatabaseHelper.ExecuteScalar(query, parameters);
            return Convert.ToDouble(result);
        }

        // Get tutor session history
        public static DataTable GetTutorSessionHistory(int tutorId)
        {
            string query = @"SELECT b.*, u.FullName as StudentName, u.Program 
                           FROM Bookings b 
                           INNER JOIN Users u ON b.StudentId = u.UserId 
                           WHERE b.TutorId = @TutorId
                           ORDER BY b.BookingDate DESC, b.StartTime DESC";
            
            SqlParameter[] parameters = new SqlParameter[]
            {
                new SqlParameter("@TutorId", tutorId)
            };
            
            return DatabaseHelper.ExecuteQuery(query, parameters);
        }
    }
}
