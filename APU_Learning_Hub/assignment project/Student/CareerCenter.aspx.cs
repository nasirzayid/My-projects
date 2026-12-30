using System;
using System.Web.UI;

namespace assignment_project.Student
{
    public partial class CareerCenter : Page
    {
        public class CareerResource
        {
            public string Title { get; set; }
            public string Provider { get; set; }
            public string Category { get; set; }
            public string Description { get; set; }
            public string Link { get; set; }
            public string Icon { get; set; }
            public string Badge { get; set; }
            public string SearchData => (Title + " " + Provider + " " + Description).ToLower();
        }

        protected global::System.Web.UI.WebControls.Repeater rptResources;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null || Session["Role"]?.ToString() != "Student")
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                BindResources();
            }
        }

        private void BindResources()
        {
            var resources = GetResourceList();
            rptResources.DataSource = resources;
            rptResources.DataBind();
        }

        private System.Collections.Generic.List<CareerResource> GetResourceList()
        {
            return new System.Collections.Generic.List<CareerResource>
            {
                // Cloud
                new CareerResource { Title = "AWS Cloud Practitioner", Provider = "Amazon", Category = "Cloud", Description = "Foundational cloud certification and concepts.", Link = "https://aws.amazon.com/certification/certified-cloud-practitioner/", Icon = "fab fa-aws", Badge = "Global #1" },
                new CareerResource { Title = "Azure Fundamentals (AZ-900)", Provider = "Microsoft", Category = "Cloud", Description = "Introduction to Azure cloud services and solutions.", Link = "https://learn.microsoft.com/en-us/certifications/exams/az-900/", Icon = "fab fa-microsoft", Badge = "Popular" },
                new CareerResource { Title = "Google Cloud Digital Leader", Provider = "Google", Category = "Cloud", Description = "Learn basic Google Cloud capabilities and benefits.", Link = "https://cloud.google.com/learn/certification/cloud-digital-leader", Icon = "fab fa-google", Badge = "Essential" },
                new CareerResource { Title = "Docker & Kubernetes", Provider = "Udemy", Category = "Cloud", Description = "Master containerization and orchestration.", Link = "https://www.udemy.com/course/docker-and-kubernetes-the-complete-guide/", Icon = "fab fa-docker", Badge = "Trending" },

                // Development
                new CareerResource { Title = "CS50 Introduction to CS", Provider = "Harvard", Category = "Development", Description = "The world's most popular CS course.", Link = "https://pll.harvard.edu/course/cs50-introduction-computer-science", Icon = "fas fa-code", Badge = "Top Pick" },
                new CareerResource { Title = "Full Stack Open", Provider = "University of Helsinki", Category = "Development", Description = "Deep dive into modern web development.", Link = "https://fullstackopen.com/en/", Icon = "fas fa-laptop-code", Badge = "Rigorous" },
                new CareerResource { Title = "Python for Everybody", Provider = "Coursera", Category = "Development", Description = "Learn Python from scratch with Dr. Chuck.", Link = "https://www.coursera.org/specializations/python", Icon = "fab fa-python", Badge = "Beginner" },
                new CareerResource { Title = "freeCodeCamp", Provider = "freeCodeCamp", Category = "Development", Description = "Extensive web and data certs for free.", Link = "https://www.freecodecamp.org/", Icon = "fab fa-free-code-camp", Badge = "Free Forever" },

                // Data / AI
                new CareerResource { Title = "Machine Learning Specialization", Provider = "Stanford/Andrew Ng", Category = "Data/AI", Description = "The definitive ML course for beginners.", Link = "https://www.coursera.org/specializations/machine-learning-introduction", Icon = "fas fa-brain", Badge = "Prestige" },
                new CareerResource { Title = "Kaggle Micro-courses", Provider = "Kaggle", Category = "Data/AI", Description = "Fast, hands-on data science lessons.", Link = "https://www.kaggle.com/learn", Icon = "fab fa-kaggle", Badge = "Practical" },
                new CareerResource { Title = "IBM Data Science", Provider = "IBM", Category = "Data/AI", Description = "Comprehensive path for aspiring data scientists.", Link = "https://www.coursera.org/professional-certificates/ibm-data-science", Icon = "fas fa-chart-pie", Badge = "Professional" },

                // Cyber
                new CareerResource { Title = "CompTIA Security+", Provider = "CompTIA", Category = "Cyber", Description = "Standard entry cyber certification for IT professionals.", Link = "https://www.comptia.org/certifications/security", Icon = "fas fa-shield-alt", Badge = "Industry" },
                new CareerResource { Title = "TryHackMe Labs", Provider = "TryHackMe", Category = "Cyber", Description = "Gamified cybersecurity training and CTFs.", Link = "https://tryhackme.com/", Icon = "fas fa-user-secret", Badge = "Hands-on" },
                new CareerResource { Title = "Cisco Intro to Cybersecurity", Provider = "Cisco NetAcad", Category = "Cyber", Description = "Foundational networking and security concepts.", Link = "https://www.netacad.com/", Icon = "fas fa-network-wired", Badge = "Essential" },

                // Business & Design
                new CareerResource { Title = "Google UX Design", Provider = "Google", Category = "Design", Description = "Complete path to becoming a UX designer.", Link = "https://www.coursera.org/professional-certificates/google-ux-design", Icon = "fas fa-pencil-alt", Badge = "Popular" },
                new CareerResource { Title = "Project Management Professional (PMP)", Provider = "PMI", Category = "Business", Description = "The gold standard for project managers worldwide.", Link = "https://www.pmi.org/certifications/project-management-pmp", Icon = "fas fa-tasks", Badge = "Prestige" },

                // Career & Academic
                new CareerResource { Title = "Virtual Internships", Provider = "Forage", Category = "Career", Description = "Simulate real-world tasks from top firms like J.P. Morgan and Deloitte.", Link = "https://www.theforage.com/", Icon = "fas fa-building", Badge = "Simulation" },
                new CareerResource { Title = "Bright Network", Provider = "Bright Network", Category = "Career", Description = "Career discovery and internship opportunities in the UK.", Link = "https://www.brightnetwork.co.uk/", Icon = "fas fa-network-wired", Badge = "Discovery" },
                new CareerResource { Title = "LinkedIn Learning", Provider = "LinkedIn", Category = "Career", Description = "Thousands of professional development courses.", Link = "https://www.linkedin.com/learning/", Icon = "fab fa-linkedin", Badge = "Professional" },
                new CareerResource { Title = "Google IT Automation", Provider = "Google", Category = "Career", Description = "Advanced Python and IT troubleshooting skills.", Link = "https://www.coursera.org/professional-certificates/google-it-automation", Icon = "fas fa-cogs", Badge = "Certification" },

                // Technical Assessment
                new CareerResource { Title = "LeetCode", Provider = "LeetCode", Category = "Technical", Description = "Practice coding interviews with thousands of problems.", Link = "https://leetcode.com/", Icon = "fas fa-terminal", Badge = "Interview Kit" },
                new CareerResource { Title = "HackerRank", Provider = "HackerRank", Category = "Technical", Description = "Sharpen your coding skills and get certified.", Link = "https://www.hackerrank.com/", Icon = "fab fa-hackerrank", Badge = "Verified" },
                new CareerResource { Title = "Stepik", Provider = "Stepik", Category = "Development", Description = "Interactive computer science and programming courses.", Link = "https://stepik.org/", Icon = "fas fa-layer-group", Badge = "Interactive" }
            };
        }
    }
}
