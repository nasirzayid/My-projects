using System;
using System.Data.SqlClient;

namespace assignment_project.DAL
{
    public static class DatabaseInitializer
    {
        public static void VerifySchema()
        {
            try
            {
                // Ensure Users table exists first (dependency)
                DatabaseHelper.ExecuteNonQuery(@"
                    IF OBJECT_ID('dbo.Users', 'U') IS NULL 
                    CREATE TABLE Users (
                        UserId INT PRIMARY KEY IDENTITY(1,1),
                        FullName NVARCHAR(100) NOT NULL,
                        TPNumber NVARCHAR(20) UNIQUE NOT NULL,
                        Email NVARCHAR(100) UNIQUE NOT NULL,
                        PasswordHash NVARCHAR(256) NOT NULL,
                        Role NVARCHAR(20) NOT NULL,
                        IntakeYear INT NULL,
                        Program NVARCHAR(100) NULL,
                        IsApproved BIT DEFAULT 0,
                        CreatedAt DATETIME DEFAULT GETDATE()
                    )");

                // Ensure Resources table exists
                DatabaseHelper.ExecuteNonQuery(@"
                    IF OBJECT_ID('dbo.Resources', 'U') IS NULL 
                    CREATE TABLE Resources (
                        ResourceId INT PRIMARY KEY IDENTITY(1,1),
                        Title NVARCHAR(200) NOT NULL,
                        Description NVARCHAR(MAX),
                        ResourceType NVARCHAR(20) DEFAULT 'File',
                        FileType NVARCHAR(20),
                        FilePath NVARCHAR(500),
                        ResourceUrl NVARCHAR(1000) NULL,
                        Category NVARCHAR(50),
                        ModuleCode NVARCHAR(20),
                        UploadedBy INT FOREIGN KEY REFERENCES Users(UserId),
                        IsPublic BIT DEFAULT 1,
                        UploadDate DATETIME DEFAULT GETDATE()
                    )");

                // Check for missing columns in Resources (if table existed but was older)
                DatabaseHelper.ExecuteNonQuery("IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Resources') AND name = 'ResourceType') " +
                    "ALTER TABLE Resources ADD ResourceType NVARCHAR(20) DEFAULT 'File'");

                DatabaseHelper.ExecuteNonQuery("IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Resources') AND name = 'ResourceUrl') " +
                    "ALTER TABLE Resources ADD ResourceUrl NVARCHAR(1000) NULL");

                // Bookings
                DatabaseHelper.ExecuteNonQuery(@"
                    IF OBJECT_ID('dbo.Bookings', 'U') IS NULL 
                    CREATE TABLE Bookings (
                        BookingId INT PRIMARY KEY IDENTITY(1,1),
                        StudentId INT FOREIGN KEY REFERENCES Users(UserId),
                        TutorId INT FOREIGN KEY REFERENCES Users(UserId),
                        Subject NVARCHAR(100),
                        BookingDate DATE,
                        StartTime TIME,
                        EndTime TIME,
                        Status NVARCHAR(20) DEFAULT 'Pending',
                        Notes NVARCHAR(MAX),
                        CreatedAt DATETIME DEFAULT GETDATE(),
                        MeetingId NVARCHAR(100) NULL,
                        CompletedAt DATETIME NULL
                    )");
                
                // Ensure missing columns exist in Bookings
                DatabaseHelper.ExecuteNonQuery("IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Bookings') AND name = 'MeetingId') " +
                    "ALTER TABLE Bookings ADD MeetingId NVARCHAR(100) NULL");

                DatabaseHelper.ExecuteNonQuery("IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Bookings') AND name = 'CompletedAt') " + 
                    "ALTER TABLE Bookings ADD CompletedAt DATETIME NULL");

                // Quiz Summary Tables
                DatabaseHelper.ExecuteNonQuery(@"
                    IF OBJECT_ID('dbo.QuizResults', 'U') IS NULL 
                    CREATE TABLE QuizResults (
                        ResultId INT PRIMARY KEY IDENTITY(1,1),
                        StudentId INT FOREIGN KEY REFERENCES Users(UserId),
                        QuizId INT NULL,
                        Score INT,
                        TotalQuestions INT,
                        CompletedAt DATETIME DEFAULT GETDATE()
                    )");

                // Study Tables
                DatabaseHelper.ExecuteNonQuery(@"
                    IF OBJECT_ID('dbo.StudentNotes', 'U') IS NULL 
                    CREATE TABLE StudentNotes (
                        NoteId INT PRIMARY KEY IDENTITY(1,1), 
                        StudentId INT FOREIGN KEY REFERENCES Users(UserId), 
                        ResourceId INT NULL FOREIGN KEY REFERENCES Resources(ResourceId), 
                        Title NVARCHAR(200) NOT NULL, 
                        Content NVARCHAR(MAX), 
                        Category NVARCHAR(50) DEFAULT 'Study',
                        LastUpdated DATETIME DEFAULT GETDATE()
                    )");

                DatabaseHelper.ExecuteNonQuery("IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('StudentNotes') AND name = 'Category') " +
                    "ALTER TABLE StudentNotes ADD Category NVARCHAR(50) DEFAULT 'Study'");

                DatabaseHelper.ExecuteNonQuery("IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('QuizResults') AND name = 'ResourceId') " +
                    "ALTER TABLE QuizResults ADD ResourceId INT NULL");

                DatabaseHelper.ExecuteNonQuery(@"
                    IF OBJECT_ID('dbo.Flashcards', 'U') IS NULL 
                    CREATE TABLE Flashcards (
                        CardId INT PRIMARY KEY IDENTITY(1,1), 
                        StudentId INT FOREIGN KEY REFERENCES Users(UserId), 
                        ResourceId INT NULL FOREIGN KEY REFERENCES Resources(ResourceId), 
                        FrontText NVARCHAR(1000) NOT NULL, 
                        BackText NVARCHAR(1000) NOT NULL, 
                        CreatedAt DATETIME DEFAULT GETDATE()
                    )");

                DatabaseHelper.ExecuteNonQuery(@"
                    IF OBJECT_ID('dbo.ResourceAccesses', 'U') IS NULL 
                    CREATE TABLE ResourceAccesses (
                        AccessId INT PRIMARY KEY IDENTITY(1,1), 
                        StudentId INT FOREIGN KEY REFERENCES Users(UserId), 
                        ResourceId INT FOREIGN KEY REFERENCES Resources(ResourceId), 
                        AccessDate DATETIME DEFAULT GETDATE()
                    )");

                // Support Tickets
                DatabaseHelper.ExecuteNonQuery(@"
                    IF OBJECT_ID('dbo.SupportTickets', 'U') IS NULL 
                    CREATE TABLE SupportTickets (
                        TicketId INT PRIMARY KEY IDENTITY(1,1),
                        UserId INT FOREIGN KEY REFERENCES Users(UserId),
                        Subject NVARCHAR(200),
                        Description NVARCHAR(MAX),
                        Status NVARCHAR(20) DEFAULT 'Open',
                        AdminReply NVARCHAR(MAX),
                        CreatedAt DATETIME DEFAULT GETDATE(),
                        UpdatedAt DATETIME DEFAULT GETDATE()
                    )");

                // Messages
                DatabaseHelper.ExecuteNonQuery(@"
                    IF OBJECT_ID('dbo.Messages', 'U') IS NULL 
                    CREATE TABLE Messages (
                        MessageId INT PRIMARY KEY IDENTITY(1,1),
                        SenderId INT FOREIGN KEY REFERENCES Users(UserId),
                        ReceiverId INT FOREIGN KEY REFERENCES Users(UserId),
                        MessageText NVARCHAR(MAX),
                        SentAt DATETIME DEFAULT GETDATE(),
                        IsRead BIT DEFAULT 0
                    )");

                SeedDemoUsers();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Database Initialization Error: " + ex.Message);
            }
        }

        private static void SeedDemoUsers()
        {
            try
            {
                // Check if admin exists
                string adminPass = Security.PasswordHelper.HashPassword("Admin123!");
                string studentPass = Security.PasswordHelper.HashPassword("Student123!");
                string tutorPass = Security.PasswordHelper.HashPassword("Tutor123!");

                object result = DatabaseHelper.ExecuteScalar("SELECT COUNT(*) FROM Users WHERE Email = 'admin@apu.edu.my'");
                if (Convert.ToInt32(result) == 0)
                {
                    // Add Admin
                    DatabaseHelper.ExecuteNonQuery(@"
                        INSERT INTO Users (FullName, TPNumber, Email, PasswordHash, Role, IsApproved) 
                        VALUES ('System Admin', 'TP000000', 'admin@apu.edu.my', @Pass, 'Admin', 1)",
                        new SqlParameter[] { new SqlParameter("@Pass", adminPass) });

                    // Add Student
                    DatabaseHelper.ExecuteNonQuery(@"
                        INSERT INTO Users (FullName, TPNumber, Email, PasswordHash, Role, IsApproved, Program, IntakeYear) 
                        VALUES ('Demo Student', 'TP012345', 'student@apu.edu.my', @Pass, 'Student', 1, 'BSc Computer Science', 2023)",
                        new SqlParameter[] { new SqlParameter("@Pass", studentPass) });

                    // Add Tutor
                    DatabaseHelper.ExecuteNonQuery(@"
                        INSERT INTO Users (FullName, TPNumber, Email, PasswordHash, Role, IsApproved, Program) 
                        VALUES ('Expert Tutor', 'TP098765', 'tutor@apu.edu.my', @Pass, 'Tutor', 1, 'Software Engineering')",
                        new SqlParameter[] { new SqlParameter("@Pass", tutorPass) });

                    // Add a welcome message
                    DatabaseHelper.ExecuteNonQuery(@"
                        INSERT INTO Messages (SenderId, ReceiverId, MessageText) 
                        SELECT u1.UserId, u2.UserId, 'Welcome to the platform! Use this message system to chat.'
                        FROM Users u1, Users u2
                        WHERE u1.Email = 'admin@apu.edu.my' AND u2.Email = 'student@apu.edu.my'");
                }
                else
                {
                    // Ensure passwords match demo buttons if they were changed
                    DatabaseHelper.ExecuteNonQuery("UPDATE Users SET PasswordHash = @Pass WHERE Email = 'admin@apu.edu.my'", new SqlParameter[] { new SqlParameter("@Pass", adminPass) });
                    DatabaseHelper.ExecuteNonQuery("UPDATE Users SET PasswordHash = @Pass WHERE Email = 'student@apu.edu.my'", new SqlParameter[] { new SqlParameter("@Pass", studentPass) });
                    DatabaseHelper.ExecuteNonQuery("UPDATE Users SET PasswordHash = @Pass WHERE Email = 'tutor@apu.edu.my'", new SqlParameter[] { new SqlParameter("@Pass", tutorPass) });
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Seeding Error: " + ex.Message);
            }
        }
    }
}
