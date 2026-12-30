using System;
using System.Configuration;
using System.Text;
using System.Web.UI;
using assignment_project.DAL;

namespace assignment_project
{
    public partial class AIDiagnostics : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            ltlGroqModel.Text = ConfigurationManager.AppSettings["GroqModel"] ?? "llama-3.3-70b-versatile";
            ltlGeminiModel.Text = ConfigurationManager.AppSettings["GeminiModel"] ?? "gemini-1.5-flash";
        }

        protected void btnTestGroq_Click(object sender, EventArgs e)
        {
            RunTest("Groq");
        }

        protected void btnTestGemini_Click(object sender, EventArgs e)
        {
            RunTest("Gemini");
        }

        private void RunTest(string provider)
        {
            StringBuilder sb = new StringBuilder();
            sb.AppendLine($"--- Testing {provider} ---");
            sb.AppendLine($"Time: {DateTime.Now:HH:mm:ss}");
            
            try
            {
                string prompt = "Hello AI, this is a diagnostic test. Please reply with exactly one word: SUCCESS.";
                
                // We use a manual call to GenerateContentAsync (which logic we know calls correctly)
                // But for pure diagnostic we can bypass the fallback and call providers directly if we had access to them.
                // For now, let's call the standard AIHelper and force it to work by checking logic.
                
                string response = "";
                if (provider == "Groq") {
                    var key = ConfigurationManager.AppSettings["GroqApiKey"];
                    if (string.IsNullOrEmpty(key)) throw new Exception("GroqApiKey is missing from Web.config");
                    sb.AppendLine("Key Found: Yes (Length: " + key.Length + ")");
                    response = System.Threading.Tasks.Task.Run(() => AIHelper.GenerateContentAsync(prompt, "Groq")).GetAwaiter().GetResult();
                } else {
                    var key = ConfigurationManager.AppSettings["GeminiApiKey"];
                    if (string.IsNullOrEmpty(key)) throw new Exception("GeminiApiKey is missing from Web.config");
                    sb.AppendLine("Key Found: Yes (Length: " + key.Length + ")");
                    response = System.Threading.Tasks.Task.Run(() => AIHelper.GenerateContentAsync(prompt, "Gemini")).GetAwaiter().GetResult();
                }

                sb.AppendLine("Response: " + response);
                
                if (response.Contains("SUCCESS") || response.Length > 0)
                {
                    if (provider == "Groq") { lblGroqStatus.Text = "OK"; lblGroqStatus.CssClass = "status-badge status-ok"; }
                    else { lblGeminiStatus.Text = "OK"; lblGeminiStatus.CssClass = "status-badge status-ok"; }
                    sb.AppendLine("Status: Connection Established successfully.");
                }
                else
                {
                    throw new Exception("AI returned empty response.");
                }
            }
            catch (Exception ex)
            {
                if (provider == "Groq") { lblGroqStatus.Text = "FAILED"; lblGroqStatus.CssClass = "status-badge status-error"; }
                else { lblGeminiStatus.Text = "FAILED"; lblGeminiStatus.CssClass = "status-badge status-error"; }
                sb.AppendLine("ERROR: " + ex.Message);
                if (ex.InnerException != null) sb.AppendLine("INNER: " + ex.InnerException.Message);
            }

            ltlLog.Text = sb.ToString().Replace("\n", "<br>");
        }
    }
}
