-- APU Digital Learning Hub Database Schema
-- Use this script to create or reset the necessary tables in your Database1.mdf database.

-- 1. Drop tables in reverse order of dependencies
IF OBJECT_ID('dbo.ResourceAccesses', 'U') IS NOT NULL DROP TABLE dbo.ResourceAccesses;
IF OBJECT_ID('dbo.StudentNotes', 'U') IS NOT NULL DROP TABLE dbo.StudentNotes;
IF OBJECT_ID('dbo.Flashcards', 'U') IS NOT NULL DROP TABLE dbo.Flashcards;
IF OBJECT_ID('dbo.TutorCertifications', 'U') IS NOT NULL DROP TABLE dbo.TutorCertifications;
IF OBJECT_ID('dbo.QuizResults', 'U') IS NOT NULL DROP TABLE dbo.QuizResults;
IF OBJECT_ID('dbo.QuizQuestions', 'U') IS NOT NULL DROP TABLE dbo.QuizQuestions;
IF OBJECT_ID('dbo.Quizzes', 'U') IS NOT NULL DROP TABLE dbo.Quizzes;
IF OBJECT_ID('dbo.Bookings', 'U') IS NOT NULL DROP TABLE dbo.Bookings;
IF OBJECT_ID('dbo.TutorAvailabilities', 'U') IS NOT NULL DROP TABLE dbo.TutorAvailabilities;
IF OBJECT_ID('dbo.Resources', 'U') IS NOT NULL DROP TABLE dbo.Resources;
-- Drop both plural and singular in case of previous manual attempts
IF OBJECT_ID('dbo.StudentBookshelf', 'U') IS NOT NULL DROP TABLE dbo.StudentBookshelf;
IF OBJECT_ID('dbo.Messages', 'U') IS NOT NULL DROP TABLE dbo.Messages;
IF OBJECT_ID('dbo.SupportTickets', 'U') IS NOT NULL DROP TABLE dbo.SupportTickets;
IF OBJECT_ID('dbo.user', 'U') IS NOT NULL DROP TABLE dbo.[user];
IF OBJECT_ID('dbo.Users', 'U') IS NOT NULL DROP TABLE dbo.Users;
GO

-- 2. Create Users Table
CREATE TABLE Users (
    UserId INT PRIMARY KEY IDENTITY(1,1),
    FullName NVARCHAR(100) NOT NULL,
    TPNumber NVARCHAR(20) UNIQUE NOT NULL,
    Email NVARCHAR(100) UNIQUE NOT NULL,
    PasswordHash NVARCHAR(256) NOT NULL,
    Role NVARCHAR(20) NOT NULL, -- Student/Tutor/Admin
    IntakeYear INT NULL,
    Program NVARCHAR(100) NULL,
    IsApproved BIT DEFAULT 0,
    CreatedAt DATETIME DEFAULT GETDATE()
);
GO

-- 3. Create Resources Table
CREATE TABLE Resources (
    ResourceId INT PRIMARY KEY IDENTITY(1,1),
    Title NVARCHAR(200) NOT NULL,
    Description NVARCHAR(MAX),
    ResourceType NVARCHAR(20) DEFAULT 'File', -- File / YouTube / Link
    FileType NVARCHAR(20),
    FilePath NVARCHAR(500),
    ResourceUrl NVARCHAR(1000) NULL,      -- YouTube URL or web link
    Category NVARCHAR(50),
    ModuleCode NVARCHAR(20),
    UploadedBy INT FOREIGN KEY REFERENCES Users(UserId),
    IsPublic BIT DEFAULT 1,
    UploadDate DATETIME DEFAULT GETDATE()
);
GO

-- 4. Create Tutor Availabilities Table
CREATE TABLE TutorAvailabilities (
    AvailabilityId INT PRIMARY KEY IDENTITY(1,1),
    TutorId INT FOREIGN KEY REFERENCES Users(UserId),
    DayOfWeek INT,
    StartTime TIME,
    EndTime TIME,
    IsActive BIT DEFAULT 1
);
GO

-- 5. Create Bookings Table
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
    CreatedAt DATETIME DEFAULT GETDATE()
);
GO

-- 6. Create Quiz Tables
CREATE TABLE Quizzes (
    QuizId INT PRIMARY KEY IDENTITY(1,1),
    Title NVARCHAR(200) NOT NULL,
    ModuleCode NVARCHAR(20),
    CreatedBy INT FOREIGN KEY REFERENCES Users(UserId),
    TimeLimit INT,
    CreatedAt DATETIME DEFAULT GETDATE()
);
GO

CREATE TABLE QuizQuestions (
    QuestionId INT PRIMARY KEY IDENTITY(1,1),
    QuizId INT FOREIGN KEY REFERENCES Quizzes(QuizId),
    QuestionText NVARCHAR(MAX),
    OptionA NVARCHAR(200),
    OptionB NVARCHAR(200),
    OptionC NVARCHAR(200),
    OptionD NVARCHAR(200),
    CorrectAnswer CHAR(1)
);
GO

CREATE TABLE QuizResults (
    ResultId INT PRIMARY KEY IDENTITY(1,1),
    StudentId INT FOREIGN KEY REFERENCES Users(UserId),
    QuizId INT FOREIGN KEY REFERENCES Quizzes(QuizId),
    Score INT,
    TotalQuestions INT,
    CompletedAt DATETIME DEFAULT GETDATE()
);
GO

-- 7. Create Certification and Tracking Tables
CREATE TABLE TutorCertifications (
    CertificationId INT PRIMARY KEY IDENTITY(1,1),
    TutorId INT FOREIGN KEY REFERENCES Users(UserId),
    HoursCompleted INT DEFAULT 0,
    EligibilityStatus NVARCHAR(20) DEFAULT 'InProgress'
);
GO

CREATE TABLE ResourceAccesses (
    AccessId INT PRIMARY KEY IDENTITY(1,1),
    StudentId INT FOREIGN KEY REFERENCES Users(UserId),
    ResourceId INT FOREIGN KEY REFERENCES Resources(ResourceId),
    AccessDate DATETIME DEFAULT GETDATE()
);
GO

-- 8. Create Study Tools Tables
CREATE TABLE StudentNotes (
    NoteId INT PRIMARY KEY IDENTITY(1,1),
    StudentId INT FOREIGN KEY REFERENCES Users(UserId),
    ResourceId INT FOREIGN KEY REFERENCES Resources(ResourceId) NULL,
    Title NVARCHAR(200) NOT NULL,
    Content NVARCHAR(MAX),
    LastUpdated DATETIME DEFAULT GETDATE()
);
GO

CREATE TABLE Flashcards (
    CardId INT PRIMARY KEY IDENTITY(1,1),
    StudentId INT FOREIGN KEY REFERENCES Users(UserId),
    ResourceId INT FOREIGN KEY REFERENCES Resources(ResourceId) NULL,
    FrontText NVARCHAR(1000) NOT NULL,
    BackText NVARCHAR(1000) NOT NULL,
    CreatedAt DATETIME DEFAULT GETDATE()
);
GO

-- 9. Create Support and Communication Tables
CREATE TABLE SupportTickets (
    TicketId INT PRIMARY KEY IDENTITY(1,1),
    UserId INT FOREIGN KEY REFERENCES Users(UserId),
    Subject NVARCHAR(200),
    Description NVARCHAR(MAX),
    Status NVARCHAR(20) DEFAULT 'Open', -- Open / Resolved
    AdminReply NVARCHAR(MAX),
    CreatedAt DATETIME DEFAULT GETDATE(),
    UpdatedAt DATETIME DEFAULT GETDATE()
);
GO

CREATE TABLE Messages (
    MessageId INT PRIMARY KEY IDENTITY(1,1),
    SenderId INT FOREIGN KEY REFERENCES Users(UserId),
    ReceiverId INT FOREIGN KEY REFERENCES Users(UserId),
    MessageText NVARCHAR(MAX),
    SentAt DATETIME DEFAULT GETDATE(),
    IsRead BIT DEFAULT 0
);
GO

CREATE TABLE StudentBookshelf (
    ShelfId INT PRIMARY KEY IDENTITY(1,1),
    StudentId INT FOREIGN KEY REFERENCES Users(UserId),
    BookTitle NVARCHAR(255),
    Author NVARCHAR(255),
    CoverId NVARCHAR(50),
    Status NVARCHAR(20) DEFAULT 'Want to Read', -- Want to Read, Reading, Completed
    Progress INT DEFAULT 0,
    LastUpdated DATETIME DEFAULT GETDATE()
);
GO
