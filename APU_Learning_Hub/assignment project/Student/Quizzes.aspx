<%@ Page Title="AI Quiz Generator" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" Async="true"
    CodeBehind="Quizzes.aspx.cs" Inherits="assignment_project.Student.Quizzes" %>

    <asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
        <style>
            .quiz-container {
                max-width: 800px;
                margin: 0 auto;
            }

            .quiz-card {
                background: rgba(255, 255, 255, 0.75);
                backdrop-filter: blur(15px);
                border-radius: 24px;
                padding: 40px;
                border: 1px solid rgba(255, 255, 255, 0.3);
                box-shadow: 0 10px 40px rgba(0, 0, 0, 0.1);
                margin-bottom: 25px;
            }

            .option-btn {
                display: block;
                width: 100%;
                text-align: left;
                padding: 18px 25px;
                margin-bottom: 12px;
                border: 1px solid rgba(0, 0, 0, 0.05);
                border-radius: 16px;
                background: rgba(255, 255, 255, 0.5);
                transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
                cursor: pointer;
                font-size: 1.05rem;
                color: #2d3436;
            }

            .option-btn:hover {
                transform: translateY(-2px);
                background: #fff;
                box-shadow: 0 4px 15px rgba(0, 102, 204, 0.1);
                border-color: rgba(0, 102, 204, 0.3);
            }

            .option-btn.selected {
                background: #0066CC !important;
                color: #fff !important;
                border-color: #0066CC !important;
                box-shadow: 0 8px 20px rgba(0, 102, 204, 0.3);
            }

            .option-btn.correct {
                background: #28a745 !important;
                color: #fff !important;
                border-color: #28a745 !important;
            }

            .option-btn.incorrect {
                background: #dc3545 !important;
                color: #fff !important;
                border-color: #dc3545 !important;
            }

            .quiz-header {
                border-bottom: 1px solid rgba(0, 0, 0, 0.05);
                margin-bottom: 30px;
                padding-bottom: 20px;
            }

            #loading-overlay {
                display: none;
                position: fixed;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                background: rgba(255, 255, 255, 0.8);
                backdrop-filter: blur(10px);
                z-index: 2000;
                flex-direction: column;
                align-items: center;
                justify-content: center;
            }
        </style>

        <div id="loading-overlay">
            <div class="spinner-border text-primary mb-3" role="status" style="width: 3rem; height: 3rem;"></div>
            <h4 id="loading-text">AI is generating your quiz...</h4>
        </div>

        <div class="row mb-4">
            <div class="col-md-12">
                <a href="Resources.aspx" class="btn btn-outline-secondary mb-3">
                    <i class="fas fa-arrow-left"></i> Back to Resources
                </a>
                <h2><i class="fas fa-vial text-success"></i> AI Quiz Generator</h2>
                <p class="text-muted">Master your modules with personalized AI quizzes.</p>
            </div>
        </div>

        <div class="quiz-container">
            <!-- Start View -->
            <asp:Panel ID="pnlStart" runat="server" CssClass="quiz-card text-center py-5">
                <i class="fas fa-robot fa-4x text-primary mb-4"></i>
                <h3>Ready to test your knowledge?</h3>
                <p class="mb-4">Select a resource to generate a quiz from, or start a general quiz based on your
                    modules.</p>

                <div class="form-group mb-4" style="max-width: 400px; margin: 0 auto;">
                    <label>Select Study Material:</label>
                    <asp:DropDownList ID="ddlResources" runat="server" CssClass="form-control" DataTextField="Title"
                        DataValueField="ResourceId">
                    </asp:DropDownList>
                </div>

                <button type="button" class="btn btn-success btn-lg px-5" onclick="generateAIQuiz()">
                    <i class="fas fa-magic"></i> Generate AI Quiz
                </button>
            </asp:Panel>

            <!-- Quiz Play View -->
            <div id="quiz-box" class="quiz-card" style="display:none;">
                <div class="quiz-header d-flex justify-content-between align-items-center">
                    <h4 id="q-title" class="mb-0">Question 1</h4>
                    <span id="q-progress" class="badge badge-pill badge-info">1 / 5</span>
                </div>
                <div class="mb-4">
                    <h5 id="q-text" class="font-weight-bold"></h5>
                </div>
                <div id="options-area">
                    <!-- Options will be injected here -->
                </div>
                <div class="mt-4 d-flex justify-content-between">
                    <div id="feedback" style="font-weight: bold;"></div>
                    <button type="button" id="next-btn" class="btn btn-primary" onclick="nextQuestion()"
                        style="display:none;">
                        Next Question <i class="fas fa-arrow-right"></i>
                    </button>
                </div>
            </div>

            <!-- Result View -->
            <div id="result-box" class="quiz-card text-center" style="display:none;">
                <i id="result-icon" class="fas fa-award fa-5x text-warning mb-4"></i>
                <h2 id="result-title">Quiz Completed!</h2>
                <h1 id="result-score" class="display-3 font-weight-bold my-4">0%</h1>
                <p id="result-msg" class="lead mb-4"></p>
                <div class="d-flex justify-content-center gap-3" style="gap:15px;">
                    <button type="button" class="btn btn-primary" onclick="location.reload()">Try Another Quiz</button>
                    <a href="Dashboard.aspx" class="btn btn-outline-secondary">Go to Dashboard</a>
                </div>
            </div>
        </div>

        <script>
            var questions = [];
            var currentIndex = 0;
            var score = 0;

            async function generateAIQuiz() {
                var ddl = document.getElementById('<%= ddlResources.ClientID %>');
                var resId = ddl.value;
                var resTitle = ddl.options[ddl.selectedIndex].text;

                if (!resId) {
                    alert("Please select a study material first.");
                    return;
                }

                showLoading(true, "Analyzing " + resTitle + "...");

                // Create an AbortController for timeout
                const controller = new AbortController();
                const timeoutId = setTimeout(() => controller.abort(), 180000); // 180 second timeout (3 minutes)

                try {
                    const response = await fetch('Quizzes.aspx/GenerateQuiz', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ resourceId: parseInt(resId) }),
                        signal: controller.signal
                    });

                    clearTimeout(timeoutId);

                    const data = await response.json();
                    if (!response.ok) {
                        throw new Error(data.Message || "Server Error");
                    }

                    let rawResult = data.d;
                    if (rawResult.startsWith('{') && rawResult.includes('"error"')) {
                        const errObj = JSON.parse(rawResult);
                        throw new Error(errObj.error);
                    }

                    // Extract JSON from potential preamble
                    // First check if it's an error JSON
                    try {
                        let parsed = JSON.parse(rawResult);
                        if (parsed.error) {
                            throw new Error(parsed.error);
                        }
                    } catch (e) {
                        // Not an error JSON or invalid JSON, continue to extraction
                        if (e.message.includes("is not valid JSON") === false && !rawResult.includes("question")) {
                             throw e;
                        }
                    }

                    let parsedData = JSON.parse(rawResult);
                    questions = parsedData.questions || parsedData;

                    if (!Array.isArray(questions) || questions.length === 0) {
                        throw new Error("No questions were generated. Please try a different resource.");
                    }

                    startQuiz();
                } catch (err) {
                    console.error("AI Generation Error:", err);
                    let msg = err.message;
                    if (err.name === 'AbortError') msg = "The request took too long (timed out). This can happen if the AI service is busy or your internet/local server is slow. Please try again.";
                    alert("AI Generation Problem: " + msg);
                } finally {
                    showLoading(false);
                }
            }

            function showLoading(show, text) {
                var el = document.getElementById('loading-overlay');
                el.style.display = show ? 'flex' : 'none';
                if (text) document.getElementById('loading-text').innerText = text;
            }

            function startQuiz() {
                document.getElementById('<%= pnlStart.ClientID %>').style.display = 'none';
                document.getElementById('quiz-box').style.display = 'block';
                currentIndex = 0;
                score = 0;
                displayQuestion();
            }

            function displayQuestion() {
                const q = questions[currentIndex];
                document.getElementById('q-title').innerText = "Question " + (currentIndex + 1);
                document.getElementById('q-progress').innerText = (currentIndex + 1) + " / " + questions.length;
                document.getElementById('q-text').innerText = q.question;
                document.getElementById('feedback').innerText = "";
                document.getElementById('next-btn').style.display = 'none';

                const area = document.getElementById('options-area');
                area.innerHTML = '';
                q.options.forEach((opt, idx) => {
                    const btn = document.createElement('button');
                    btn.type = 'button';
                    btn.className = 'option-btn';
                    btn.innerText = opt;
                    btn.onclick = () => selectOption(btn, idx);
                    area.appendChild(btn);
                });
            }

            function selectOption(btn, idx) {
                const q = questions[currentIndex];
                const btns = document.querySelectorAll('.option-btn');
                btns.forEach(b => b.disabled = true); // Disable all

                if (idx === q.correctIndex) {
                    btn.className = 'option-btn correct';
                    document.getElementById('feedback').innerHTML = '<span class="text-success"><i class="fas fa-check-circle"></i> Correct!</span>';
                    score++;
                } else {
                    btn.className = 'option-btn incorrect';
                    btns[q.correctIndex].className = 'option-btn correct';
                    document.getElementById('feedback').innerHTML = '<span class="text-danger"><i class="fas fa-times-circle"></i> Incorrect.</span>';
                }

                document.getElementById('next-btn').style.display = 'block';
                if (currentIndex === questions.length - 1) {
                    document.getElementById('next-btn').innerText = "View Results";
                }
            }

            function nextQuestion() {
                currentIndex++;
                if (currentIndex < questions.length) {
                    displayQuestion();
                } else {
                    showResults();
                }
            }

            function showResults() {
                document.getElementById('quiz-box').style.display = 'none';
                document.getElementById('result-box').style.display = 'block';

                const pct = Math.round((score / questions.length) * 100);
                document.getElementById('result-score').innerText = pct + "%";

                if (pct >= 80) {
                    document.getElementById('result-title').innerText = "Outstanding! 🌟";
                    document.getElementById('result-msg').innerText = "You have a great grasp of this topic. Keep it up!";
                    document.getElementById('result-icon').className = "fas fa-award fa-5x text-warning mb-4";
                } else if (pct >= 50) {
                    document.getElementById('result-title').innerText = "Good Job! 👍";
                    document.getElementById('result-msg').innerText = "You are on the right track. Review the topics you missed to improve further.";
                    document.getElementById('result-icon').className = "fas fa-check-circle fa-5x text-success mb-4";
                } else {
                    document.getElementById('result-title').innerText = "Room for Improvement";
                    document.getElementById('result-msg').innerText = "Don't discourage! Review the resource and try again. Practice makes perfect.";
                    document.getElementById('result-icon').className = "fas fa-redo-alt fa-5x text-muted mb-4";
                }

                // Save score to DB
                saveQuizResult(score, questions.length);
            }

            async function saveQuizResult(score, total) {
                var ddl = document.getElementById('<%= ddlResources.ClientID %>');
                var resId = ddl.value;

                try {
                    await fetch('Quizzes.aspx/SaveQuizResult', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ 
                            resourceId: parseInt(resId),
                            score: score,
                            total: total
                        })
                    });
                    console.log("Result saved successfully.");
                } catch (err) {
                    console.error("Failed to save result:", err);
                }
            }

            // Auto-select resource if ID in URL
            window.onload = function () {
                const urlParams = new URLSearchParams(window.location.search);
                const resId = urlParams.get('res');
                if (resId) {
                    const ddl = document.getElementById('<%= ddlResources.ClientID %>');
                    ddl.value = resId;
                    if (ddl.value) generateAIQuiz(); // Auto start if valid ID
                }
            };
        </script>
    </asp:Content>