using System;
using System.Net.Http;
using System.Text;
using System.Threading.Tasks;
using System.Configuration;
using Newtonsoft.Json;

namespace assignment_project.DAL
{
    public static class AIHelper
    {
        private static readonly HttpClient _client = new HttpClient() { Timeout = TimeSpan.FromSeconds(150) };

        public static async Task<string> GenerateContentAsync(string prompt, bool expectJson = false)
        {
            return await GenerateContentAsync(prompt, null, expectJson);
        }

        public static async Task<string> GenerateContentAsync(string prompt, string forcedProvider, bool expectJson = false)
        {
            StringBuilder errorLog = new StringBuilder();
            try
            {
                // Provider 1: Groq (Primary)
                var groqKey = ConfigurationManager.AppSettings["GroqApiKey"]?.Trim();
                if (!string.IsNullOrEmpty(groqKey) && groqKey.Length > 10 && (string.IsNullOrEmpty(forcedProvider) || forcedProvider == "Groq"))
                {
                    try
                    {
                        return await GenerateGroqContentAsync(prompt, groqKey, expectJson);
                    }
                    catch (Exception ex)
                    {
                        errorLog.AppendLine($"Groq Failed: {ex.Message}");
                        if (!string.IsNullOrEmpty(forcedProvider)) throw; // Re-throw if specifically testing this
                        System.Diagnostics.Debug.WriteLine("Groq Provider Error: " + ex.Message);
                    }
                }
 
                // Provider 2: Gemini (Fallback)
                var geminiKey = ConfigurationManager.AppSettings["GeminiApiKey"]?.Trim();
                if (!string.IsNullOrEmpty(geminiKey) && geminiKey.Length > 10 && (string.IsNullOrEmpty(forcedProvider) || forcedProvider == "Gemini"))
                {
                    try
                    {
                        return await GenerateGeminiContentAsync(prompt, geminiKey, expectJson);
                    }
                    catch (Exception ex)
                    {
                        errorLog.AppendLine($"Gemini Failed: {ex.Message}");
                        if (!string.IsNullOrEmpty(forcedProvider)) throw; // Re-throw if specifically testing this
                        System.Diagnostics.Debug.WriteLine("Gemini Provider Error: " + ex.Message);
                    }
                }

                throw new Exception("All AI providers failed. Logs: " + errorLog.ToString());
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("CRITICAL AI FAILURE: " + ex.ToString());
                return expectJson ? $"{{\"error\": \"AI Restoration Level Failure: {ex.Message}\"}}" : $"Error: {ex.Message}";
            }
        }

        private static async Task<string> GenerateGroqContentAsync(string prompt, string apiKey, bool expectJson)
        {
            var url = "https://api.groq.com/openai/v1/chat/completions";
            var model = ConfigurationManager.AppSettings["GroqModel"] ?? "llama-3.3-70b-versatile";
            var requestBody = new
            {
                model = model,
                messages = new[]
                {
                    new { role = "user", content = prompt }
                },
                temperature = expectJson ? 0.2 : 0.5,
                response_format = expectJson ? new { type = "json_object" } : null
            };

            var json = JsonConvert.SerializeObject(requestBody);
            
            using (var request = new HttpRequestMessage(HttpMethod.Post, url))
            {
                request.Headers.Add("Authorization", $"Bearer {apiKey}");
                request.Content = new StringContent(json, Encoding.UTF8, "application/json");

                var response = await _client.SendAsync(request);

                if (!response.IsSuccessStatusCode)
                {
                    var errorMsg = await response.Content.ReadAsStringAsync();
                    throw new Exception($"Groq API returned {response.StatusCode}: {errorMsg}");
                }

                var responseString = await response.Content.ReadAsStringAsync();
                dynamic result = JsonConvert.DeserializeObject(responseString);
                string aiResponse = result?.choices?[0]?.message?.content ?? "";

                if (string.IsNullOrEmpty(aiResponse))
                    throw new Exception("Groq returned an empty response.");

                return CleanAIResponse(aiResponse, expectJson);
            }
        }

        private static async Task<string> GenerateGeminiContentAsync(string prompt, string apiKey, bool expectJson)
        {
            var model = ConfigurationManager.AppSettings["GeminiModel"] ?? "gemini-1.5-flash";
            var url = $"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent?key={apiKey}";
            var requestBody = new
            {
                contents = new[]
                {
                    new { parts = new[] { new { text = prompt } } }
                },
                generationConfig = new
                {
                    response_mime_type = expectJson ? "application/json" : "text/plain",
                    temperature = expectJson ? 0.2 : 0.7
                }
            };

            var json = JsonConvert.SerializeObject(requestBody);
            
            using (var request = new HttpRequestMessage(HttpMethod.Post, url))
            {
                request.Content = new StringContent(json, Encoding.UTF8, "application/json");

                var response = await _client.SendAsync(request);

                if (!response.IsSuccessStatusCode)
                {
                    var errorMsg = await response.Content.ReadAsStringAsync();
                    throw new Exception($"Gemini API returned {response.StatusCode}: {errorMsg}");
                }

                var responseString = await response.Content.ReadAsStringAsync();
                dynamic result = JsonConvert.DeserializeObject(responseString);
                string aiResponse = result?.candidates?[0]?.content?.parts?[0]?.text ?? "";

                if (string.IsNullOrEmpty(aiResponse))
                    throw new Exception("Gemini returned an empty response.");

                return CleanAIResponse(aiResponse, expectJson);
            }
        }

        private static string CleanAIResponse(string raw, bool expectJson)
        {
            if (string.IsNullOrWhiteSpace(raw)) return expectJson ? "[]" : "";
            
            var cleaned = raw.Trim();
            
            if (expectJson)
            {
                // 1. Remove ANY markdown code block wrappers (```json ... ``` or ``` ... ```)
                cleaned = System.Text.RegularExpressions.Regex.Replace(cleaned, @"^```(?:json)?\s*", "", System.Text.RegularExpressions.RegexOptions.IgnoreCase);
                cleaned = System.Text.RegularExpressions.Regex.Replace(cleaned, @"\s*```$", "", System.Text.RegularExpressions.RegexOptions.IgnoreCase);

                // 2. Locate the first { or [ and last } or ] to strip conversational filler
                int startBrace = cleaned.IndexOf('{');
                int startBracket = cleaned.IndexOf('[');
                int start = -1;

                if (startBrace != -1 && startBracket != -1) start = Math.Min(startBrace, startBracket);
                else if (startBrace != -1) start = startBrace;
                else if (startBracket != -1) start = startBracket;

                int endBrace = cleaned.LastIndexOf('}');
                int endBracket = cleaned.LastIndexOf(']');
                int end = Math.Max(endBrace, endBracket);

                if (start != -1 && end != -1 && end > start)
                {
                    cleaned = cleaned.Substring(start, end - start + 1);
                }
                
                // Final validation: Ensure it actually looks like JSON
                cleaned = cleaned.Trim();
                if (!(cleaned.StartsWith("{") || cleaned.StartsWith("[")) || !(cleaned.EndsWith("}") || cleaned.EndsWith("]")))
                {
                    System.Diagnostics.Debug.WriteLine("WARNING: AI returned non-JSON content under expectJson=true: " + cleaned);
                    return "[]";
                }
            }
            else
            {
                // Plain text cleaning: just strip potential markdown fences if they escaped
                cleaned = System.Text.RegularExpressions.Regex.Replace(cleaned, @"^```[a-z]*\n?", "", System.Text.RegularExpressions.RegexOptions.IgnoreCase);
                cleaned = System.Text.RegularExpressions.Regex.Replace(cleaned, @"\n?```$", "", System.Text.RegularExpressions.RegexOptions.IgnoreCase);
            }
            
            return cleaned.Trim();
        }
    }
}

