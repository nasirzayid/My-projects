<%@ Page Title="About Us" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="About.aspx.cs"
    Inherits="assignment_project.About" %>

    <asp:Content ID="HeadContentExtra" ContentPlaceHolderID="HeadContent" runat="server">
        <style>
            /* Override body and container for the hero section to stretch full width */
            .body-content {
                padding: 0 !important;
                max-width: 100% !important;
                width: 100% !important;
            }

            .about-section {
                padding: 2rem 1rem 8rem 1rem;
                background-color: #f9f9f9;
                color: #333;
                font-family: 'Inter', system-ui, sans-serif;
                margin-top: -60px;
                /* Offset master page nav */
                padding-top: 80px;
            }

            .max-w-6xl {
                max-width: 1152px;
                margin: 0 auto;
                position: relative;
            }

            .social-header {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 2rem;
                width: 85%;
                position: absolute;
                top: 1rem;
                z-index: 10;
            }

            .who-we-are {
                display: flex;
                align-items: center;
                gap: 0.5rem;
                font-size: 1.25rem;
            }

            .who-we-are .asterisk {
                color: #E31837;
                /* APU Red */
                animation: spin 4s linear infinite;
            }

            @keyframes spin {
                100% {
                    transform: rotate(360deg);
                }
            }

            .who-we-are .text {
                font-size: 0.875rem;
                font-weight: 600;
                color: #4b5563;
            }

            .social-links {
                display: flex;
                gap: 1rem;
            }

            .social-icon {
                width: 32px;
                height: 32px;
                border: 1px solid #e5e7eb;
                background-color: #f3f4f6;
                border-radius: 0.5rem;
                display: flex;
                align-items: center;
                justify-content: center;
                cursor: pointer;
                transition: all 0.2s;
            }

            .social-icon:hover {
                background-color: #e5e7eb;
            }

            .social-icon img {
                width: 20px;
                height: 20px;
            }

            .image-container {
                position: relative;
                margin-bottom: 2rem;
                width: 100%;
            }

            .image-container svg {
                width: 100%;
                height: auto;
                display: block;
            }

            .stats-row {
                display: flex;
                flex-wrap: wrap;
                justify-content: space-between;
                align-items: center;
                padding: 0.75rem 0;
                font-size: 0.875rem;
            }

            .stat-group {
                display: flex;
                gap: 1rem;
            }

            .stat-item {
                display: flex;
                align-items: center;
                gap: 0.5rem;
                margin-bottom: 0.5rem;
            }

            .stat-highlight {
                color: #E31837;
                /* APU Red */
                font-weight: 700;
            }

            .stat-label {
                color: #4b5563;
            }

            .stat-divider {
                color: #d1d5db;
            }

            .right-stats-group {
                position: absolute;
                right: 0;
                bottom: 4rem;
                display: flex;
                flex-direction: column;
                align-items: flex-end;
                gap: 0;
            }

            @media (max-width: 1024px) {
                .right-stats-group {
                    position: static;
                    flex-direction: row;
                    gap: 1rem;
                }
            }

            .main-content-grid {
                display: grid;
                grid-template-columns: 2fr 1fr;
                gap: 2rem;
                margin-top: 2rem;
            }

            @media (max-width: 768px) {
                .main-content-grid {
                    grid-template-columns: 1fr;
                }
            }

            .main-title {
                font-size: clamp(1.5rem, 5vw, 3rem);
                line-height: 1.1;
                font-weight: 600;
                color: #111827;
                margin-bottom: 2rem;
            }

            .main-title .word {
                display: inline-block;
                overflow: hidden;
                vertical-align: top;
                margin-right: 0.25rem;
            }

            .main-title .word span {
                display: inline-block;
                transform: translateY(100%);
            }

            .text-columns {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 2rem;
                color: #4b5563;
                font-size: 1rem;
            }

            @media (max-width: 640px) {
                .text-columns {
                    grid-template-columns: 1fr;
                }
            }

            .text-columns p {
                line-height: 1.625;
                text-align: justify;
            }

            .contact-card {
                text-align: right;
            }

            .contact-title {
                color: #E31837;
                font-size: 1.5rem;
                font-weight: 700;
                margin-bottom: 0.5rem;
            }

            .contact-subtitle {
                color: #4b5563;
                font-size: 0.875rem;
                margin-bottom: 2rem;
            }

            .contact-prompt {
                color: #111827;
                font-weight: 500;
                margin-bottom: 1.5rem;
            }

            .btn-collaborate {
                background-color: #171717;
                color: white;
                border: 1px solid #404040;
                box-shadow: 0 10px 15px -3px rgba(23, 23, 23, 0.4);
                padding: 0.75rem 1.25rem;
                border-radius: 0.5rem;
                font-weight: 600;
                display: inline-flex;
                align-items: center;
                gap: 0.5rem;
                cursor: pointer;
                transition: all 0.3s;
                text-decoration: none;
            }

            .btn-collaborate:hover {
                background-color: #0a0a0a;
                gap: 1rem;
                color: white;
                text-decoration: none;
            }

            /* Initial state for GSAP smooth reveal */
            .gs-reveal,
            .gs-scale {
                opacity: 0;
            }

            .gs-scale {
                filter: none !important;
            }

            @media (max-width: 768px) {
                .social-header {
                    position: static;
                    width: 100%;
                    margin-bottom: 1rem;
                    margin-top: 1rem;
                }

                .about-section {
                    padding-top: 20px;
                }
            }
        </style>
    </asp:Content>

    <asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
        <section class="about-section">
            <div class="max-w-6xl">

                <div class="social-header">
                    <div class="who-we-are">
                        <span class="asterisk">✱</span>
                        <span class="text gs-reveal">WHO WE ARE</span>
                    </div>
                    <div class="social-links">
                        <a href="#" class="social-icon gs-reveal"><img
                                src="https://pro-section.ui-layouts.com/facebook.svg" alt="fb" /></a>
                        <a href="#" class="social-icon gs-reveal"><img
                                src="https://pro-section.ui-layouts.com/instagram.svg" alt="insta" /></a>
                        <a href="#" class="social-icon gs-reveal"><img
                                src="https://pro-section.ui-layouts.com/linkedin.svg" alt="linkedin" /></a>
                        <a href="#" class="social-icon gs-reveal"><img
                                src="https://pro-section.ui-layouts.com/youtube.svg" alt="youtube" /></a>
                    </div>
                </div>

                <div class="image-container gs-scale">
                    <!-- Using a standard container with rounded corners and shadow to display the image crisply without SVG clipping artifacts -->
                    <div
                        style="width: 100%; height: 400px; border-radius: 24px; overflow: hidden; box-shadow: 0 20px 40px rgba(0,0,0,0.1); position: relative;">
                        <div style="position: absolute; inset: 0; background-color: #f1f1f1; z-index: 0;"></div>
                        <img src="https://www.wemsbd.com/wp-content/uploads/2020/03/apu-1.jpg" alt="APU Campus"
                            style="width: 100%; height: 100%; object-fit: cover; position: relative; z-index: 1;"
                            onerror="this.src='https://images.unsplash.com/photo-1541339907198-e08756dedf3f?w=1200&auto=format&fit=crop'" />
                    </div>
                </div>
                <div class="stats-row">
                    <div class="stat-group gs-reveal">
                        <div class="stat-item">
                            <span class="stat-highlight">10+</span>
                            <span class="stat-label">years of excellence</span>
                            <span class="stat-divider">|</span>
                        </div>
                        <div class="stat-item">
                            <span class="stat-highlight">10,000+</span>
                            <span class="stat-label">students</span>
                        </div>
                    </div>

                    <div class="right-stats-group gs-reveal">
                        <div class="stat-item" style="font-size: 2rem;">
                            <span class="stat-highlight" style="margin-right:0.5rem;">50+</span>
                            <span class="stat-label" style="text-transform: uppercase;">MODULES</span>
                        </div>
                        <div class="stat-item">
                            <span class="stat-highlight">95%</span>
                            <span class="stat-label">student success rate</span>
                        </div>
                    </div>
                </div>

                <div class="main-content-grid">
                    <div>
                        <h1 class="main-title" id="animated-title">
                            Crafting Learning That Makes a Difference.
                        </h1>

                        <div class="text-columns gs-reveal">
                            <div>
                                <p>Our journey began with a passionate commitment to academic excellence and evolved
                                    into a comprehensive digital learning platform. We specialize in transforming
                                    educational resources into accessible materials that help students thrive.</p>
                            </div>
                            <div>
                                <p>Every student has a unique path, and we specialize in supporting yours with clarity
                                    and precision. By blending expert tutoring with peer knowledge, we create an
                                    environment that resonates with active learners.</p>
                            </div>
                        </div>
                    </div>

                    <div class="contact-card">
                        <div class="gs-reveal">
                            <div class="contact-title">APU HUB</div>
                            <div class="contact-subtitle">Digital Resources | Expert Tutoring</div>
                        </div>

                        <div class="contact-prompt gs-reveal">
                            Ready to transform your academic potential into results?
                        </div>

                        <a href="Register.aspx" class="btn-collaborate gs-reveal">
                            LET'S COLLABORATE <i class="fas fa-arrow-right"></i>
                        </a>
                    </div>
                </div>

            </div>
        </section>
    </asp:Content>

    <asp:Content ID="ScriptsExtra" ContentPlaceHolderID="ScriptsContent" runat="server">
        <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.2/gsap.min.js"></script>
        <script>
            document.addEventListener('DOMContentLoaded', () => {

                // Text Splitting Logic for the VerticalCutReveal effect
                const titleElement = document.getElementById('animated-title');
                if (titleElement) {
                    const text = titleElement.innerText.trim();
                    titleElement.innerHTML = '';
                    const words = text.split(' ');

                    words.forEach((word) => {
                        const wordSpan = document.createElement('span');
                        wordSpan.className = 'word';

                        const innerSpan = document.createElement('span');
                        innerSpan.innerText = word;

                        wordSpan.appendChild(innerSpan);
                        titleElement.appendChild(wordSpan);
                    });

                    // Animate the words (VerticalCutReveal equivalent)
                    gsap.to('#animated-title .word span', {
                        y: '0%',
                        duration: 0.8,
                        stagger: 0.1,
                        ease: "power3.out",
                        delay: 1.0
                    });
                }

                // General staggering reveals
                gsap.fromTo('.gs-reveal',
                    { y: 20, opacity: 0 },
                    { y: 0, opacity: 1, duration: 0.8, stagger: 0.15, ease: "power2.out", delay: 0.1 }
                );

                // Image scaling reveal
                gsap.fromTo('.gs-scale',
                    { opacity: 0, scale: 0.95 },
                    { opacity: 1, scale: 1, duration: 1.2, ease: "power2.out", delay: 0.3 }
                );
            });
        </script>
    </asp:Content>