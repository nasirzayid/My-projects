# APU Digital Learning Hub

A learning platform for university students, tutors and admins. Students can study with AI tools, find resources and book live tutoring sessions, all in one place.

> University assignment. This is a student project, not an official Asia Pacific University website.

## Features

**Students**
- AI-generated quizzes and flashcards based on learning resources
- AI tutor chat and AI note summaries
- Resource library with files, links and YouTube videos
- Book search and personal bookshelf (Open Library)
- Tutor booking and live video meeting rooms
- Career center with courses and certifications

**Tutors**
- Set availability and accept or decline bookings
- Live meeting rooms and session history
- Certificates based on completed tutoring hours

**Admins**
- Approve and manage users
- Add and remove learning resources
- Reports on bookings, resources and registrations
- Support ticket desk

All users also get messaging, profiles and support.

## Languages

| Language | Share of the code | Used for |
|---|---|---|
| C# | 37% | Server logic, database access, AI requests |
| HTML / ASP.NET markup | 32% | Pages |
| CSS | 19% | Styling and animation |
| JavaScript | 10% | Quizzes, flashcards, video calls |
| SQL | 2% | Database tables |

Counted from the project's own code, without libraries or generated files.

## Built with

ASP.NET Web Forms (.NET Framework), SQL Server LocalDB, Bootstrap 5, jQuery, GSAP, PeerJS, Groq API, Gemini API, Open Library API

## Run it

You need Windows and Visual Studio with the **ASP.NET and web development** workload.

1. Open `assignment project.slnx` in Visual Studio and restore the NuGet packages.
2. In `App_Data`, add a new SQL Server Database named `Database1.mdf`, then run `Schema.sql` on it.
3. For the AI features, copy `Secrets.config.example` to `Secrets.config` and add your own Groq or Gemini key.
4. Press **F5**. Demo accounts are created on first run and can be filled in from the login page.
