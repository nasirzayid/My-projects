<%@ Page Title="AI Flashcards" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" Async="true"
    CodeBehind="Flashcards.aspx.cs" Inherits="assignment_project.Student.Flashcards" %>

    <asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
        <style>
            .flashcard-container {
                perspective: 1000px;
                max-width: 500px;
                margin: 40px auto;
                height: 350px;
                cursor: pointer;
            }

            .flashcard {
                position: relative;
                width: 100%;
                height: 100%;
                transition: transform 0.6s;
                transform-style: preserve-3d;
                box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
                border-radius: 20px;
            }

            .flashcard.flipped {
                transform: rotateY(180deg);
            }

            .card-face {
                position: absolute;
                width: 100%;
                height: 100%;
                backface-visibility: hidden;
                display: flex;
                align-items: center;
                justify-content: center;
                padding: 40px;
                text-align: center;
                border-radius: 20px;
                font-size: 1.4rem;
                background: #fff;
                border: 2px solid #eee;
            }

            .card-back {
                transform: rotateY(180deg);
                background: #f0f7ff;
                color: #003366;
            }

            .controls {
                text-align: center;
                margin-top: 30px;
            }

            .card-count {
                font-size: 1.1rem;
                color: #666;
                margin-bottom: 20px;
            }

            #flash-loading {
                display: none;
                position: fixed;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                background: rgba(255, 255, 255, 0.9);
                z-index: 2000;
                flex-direction: column;
                align-items: center;
                justify-content: center;
            }
        </style>

        <div id="flash-loading">
            <div class="spinner-grow text-warning mb-3" style="width: 3rem; height: 3rem;"></div>
            <h4 id="flash-loading-text">AI is crafting your study cards...</h4>
        </div>

        <div class="row mb-4">
            <div class="col-md-12 text-center">
                <a href="Resources.aspx" class="btn btn-outline-secondary mb-3">
                    <i class="fas fa-arrow-left"></i> Back to Resources
                </a>
                <a href="Dashboard.aspx" class="btn btn-outline-secondary mb-3">
                    <i class="fas fa-home"></i> Back to Dashboard
                </a>
                <h2><i class="fas fa-layer-group text-warning"></i> AI Flashcard Studio</h2>
                <p class="text-muted">Active recall is the fastest way to learn. Let AI help you.</p>
            </div>
        </div>

        <div class="row justify-content-center mb-4">
            <div class="col-md-6">
                <div class="card p-3 shadow-sm border-0" style="border-radius:15px;">
                    <label class="small text-uppercase font-weight-bold text-muted">Generate from Resource:</label>
                    <div class="d-flex gap-2" style="gap:10px;">
                        <asp:DropDownList ID="ddlResources" runat="server" CssClass="form-control" DataTextField="Title"
                            DataValueField="ResourceId"></asp:DropDownList>
                        <button type="button" class="btn btn-warning" onclick="generateCards()">
                            <i class="fas fa-magic"></i> Generate
                        </button>
                    </div>
                </div>
            </div>
        </div>

        <div id="flashcard-box" style="display:none;">
            <div class="card-count text-center">Card <span id="current-num">1</span> of <span id="total-num">5</span>
            </div>

            <div class="flashcard-container" onclick="flipCard()">
                <div id="the-card" class="flashcard">
                    <div class="card-face card-front">
                        <p id="front-text">Front</p>
                    </div>
                    <div class="card-face card-back">
                        <p id="back-text">Back</p>
                    </div>
                </div>
            </div>

            <div class="controls d-flex justify-content-center gap-3" style="gap:20px;">
                <button type="button" class="btn btn-outline-primary btn-lg rounded-pill" onclick="prevCard()">
                    <i class="fas fa-arrow-left"></i> Previous
                </button>
                <button type="button" class="btn btn-primary btn-lg rounded-pill px-5" onclick="nextCard()">
                    Next <i class="fas fa-arrow-right"></i>
                </button>
            </div>
        </div>

        <div id="empty-state" class="text-center py-5">
            <i class="far fa-copy fa-4x text-muted mb-3"></i>
            <h4>No cards generated yet.</h4>
            <p class="text-muted">Select a resource above and click "Generate" to start studying.</p>
        </div>

        <script>
            var cards = [];
            var currentIdx = 0;

            async function generateCards() {
                var resId = document.getElementById('<%= ddlResources.ClientID %>').value;
                var resTitle = document.getElementById('<%= ddlResources.ClientID %>').options[document.getElementById('<%= ddlResources.ClientID %>').selectedIndex].text;

                showLoading(true, "AI is extracting key facts from " + resTitle + "...");

                // Create an AbortController for timeout
                const controller = new AbortController();
                const timeoutId = setTimeout(() => controller.abort(), 180000); // 180 second timeout

                try {
                    const response = await fetch('Flashcards.aspx/GenerateFlashcards', {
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

                    let textResult = data.d;
                    if (textResult.startsWith('{') && textResult.includes('"error"')) {
                        const errObj = JSON.parse(textResult);
                        throw new Error(errObj.error);
                    }

                    let parsedData = JSON.parse(textResult);
                    cards = parsedData.cards || parsedData;

                    if (!Array.isArray(cards) || cards.length === 0) {
                        throw new Error("AI returned invalid flashcard data format.");
                    }

                    startStudy();
                } catch (err) {
                    console.error("Flashcard Generation Error:", err);
                    let msg = err.message;
                    if (err.name === 'AbortError') msg = "The AI is taking too long to respond. Please try again.";
                    alert("Flashcard Generation Problem: " + msg);
                } finally {
                    showLoading(false);
                }
            }

            function showLoading(show, text) {
                var el = document.getElementById('flash-loading');
                el.style.display = show ? 'flex' : 'none';
                if (text) document.getElementById('flash-loading-text').innerText = text;
            }

            function startStudy() {
                document.getElementById('empty-state').style.display = 'none';
                document.getElementById('flashcard-box').style.display = 'block';
                currentIdx = 0;
                displayCard();
            }

            function displayCard() {
                const card = cards[currentIdx];
                document.getElementById('the-card').classList.remove('flipped');
                document.getElementById('current-num').innerText = currentIdx + 1;
                document.getElementById('total-num').innerText = cards.length;
                document.getElementById('front-text').innerText = card.front;
                document.getElementById('back-text').innerText = card.back;
            }

            function flipCard() {
                document.getElementById('the-card').classList.toggle('flipped');
            }

            function nextCard() {
                if (currentIdx < cards.length - 1) {
                    currentIdx++;
                    displayCard();
                } else {
                    alert("You've finished the deck! Re-review or pick another resource.");
                }
            }

            function prevCard() {
                if (currentIdx > 0) {
                    currentIdx--;
                    displayCard();
                }
            }

            window.onload = function () {
                const urlParams = new URLSearchParams(window.location.search);
                const resId = urlParams.get('res');
                if (resId) {
                    document.getElementById('<%= ddlResources.ClientID %>').value = resId;
                    if (document.getElementById('<%= ddlResources.ClientID %>').value) generateCards();
                }
            };
        </script>
    </asp:Content>