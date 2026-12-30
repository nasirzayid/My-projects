<%@ Page Title="Home" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs"
    Inherits="assignment_project._Default" %>

    <asp:Content ID="HeadContentExtra" ContentPlaceHolderID="HeadContent" runat="server">
        <style>
            /* Core Restarts */
            .body-content {
                padding: 0 !important;
                max-width: 100% !important;
                width: 100% !important;
                margin-top: 0 !important;
            }

            body {
                background-color: #f59e0b;
                color: #f9fafb;
                overflow-x: hidden;
                font-family: 'Inter', system-ui, sans-serif;
            }

            .hero-section {
                position: relative;
                width: 100vw;
                min-height: 100vh;
                left: 50%;
                right: 50%;
                margin-left: -50vw;
                margin-right: -50vw;
                display: flex;
                flex-direction: column;
                align-items: center;
                justify-content: center;
                /* Overlap the master page header */
                margin-top: -60px;
                padding-top: 120px;
                padding-bottom: 80px;
                overflow: hidden;
            }

            /* Premium Parallax Background Image */
            .hero-bg {
                position: absolute;
                inset: -20px;
                z-index: 0;
                background-image: url('https://cybersecurity-excellence-awards.com/wp-content/uploads/146578.jpg');
                background-size: cover;
                background-position: center;
                /* Provide some fallback styles */
                background-color: #030712;
                background-attachment: scroll;
                /* safer than fixed for some devices */
                filter: blur(8px) brightness(0.6);
                transform: scale(1.05);
                /* hide blurred edges */
            }

            /* Sleek Dark Gradient Overlay */
            .hero-overlay {
                position: absolute;
                inset: 0;
                z-index: 1;
                background: linear-gradient(180deg, rgba(3, 7, 18, 0.7) 0%, rgba(0, 11, 24, 0.92) 50%, #030712 100%);
            }

            /* Interactive Particle Canvas */
            #particle-canvas {
                position: absolute;
                inset: 0;
                z-index: 2;
                pointer-events: none;
                width: 100%;
                height: 100%;
            }

            /* Content Layer */
            .hero-content {
                position: relative;
                z-index: 10;
                text-align: center;
                max-width: 1200px;
                padding: 0 20px;
                display: flex;
                flex-direction: column;
                align-items: center;
                justify-content: center;
                width: 100%;
            }

            /* APU Premium Pill Badge */
            .university-badge {
                display: inline-flex;
                align-items: center;
                gap: 10px;
                padding: 8px 24px;
                border-radius: 50px;
                background: rgba(255, 255, 255, 0.05);
                border: 1px solid rgba(255, 255, 255, 0.1);
                backdrop-filter: blur(16px);
                -webkit-backdrop-filter: blur(16px);
                margin-bottom: 2rem;
                box-shadow: 0 4px 24px -6px rgba(0, 0, 0, 0.5);
                transition: all 0.3s ease;
            }

            .university-badge:hover {
                background: rgba(255, 255, 255, 0.1);
                border-color: rgba(255, 204, 0, 0.3);
                transform: translateY(-2px);
            }

            .university-badge .icon {
                color: #f59e0b;
                font-size: 0.9rem;
            }

            .university-badge span {
                color: #f3f4f6;
                font-size: 0.85rem;
                font-weight: 600;
                letter-spacing: 2px;
                text-transform: uppercase;
            }

            /* Modern Typography Hierarchy */
            .main-title {
                font-size: clamp(2.5rem, 6vw, 5.5rem);
                /* Responsive sizing */
                font-weight: 800;
                line-height: 1.1;
                letter-spacing: -0.02em;
                margin-bottom: 1.5rem;
                color: #ffffff;
            }

            .text-gradient {
                color: #FFCC00;
                display: inline-block;
                position: relative;
                padding-bottom: 0.1em;
                /* fix clipping */
            }

            .subtitle {
                font-size: clamp(1.05rem, 2vw, 1.35rem);
                color: #9ca3af;
                max-width: 800px;
                margin: 0 auto 3.5rem auto;
                line-height: 1.7;
                font-weight: 400;
            }

            .subtitle span {
                color: #e5e7eb;
                font-weight: 600;
            }

            /* High-Fidelity Glassmorphism Buttons */
            .action-group {
                display: flex;
                gap: 20px;
                flex-wrap: wrap;
                justify-content: center;
                margin-bottom: 5rem;
            }

            .btn-glass {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                gap: 12px;
                padding: 16px 36px;
                border-radius: 16px;
                font-size: 1.1rem;
                font-weight: 600;
                text-decoration: none;
                transition: all 0.4s cubic-bezier(0.2, 0.8, 0.2, 1);
                backdrop-filter: blur(20px);
                -webkit-backdrop-filter: blur(20px);
                position: relative;
                overflow: hidden;
            }

            .btn-primary {
                background: rgba(255, 204, 0, 0.9);
                color: #000B18;
                box-shadow: 0 10px 40px -10px rgba(255, 204, 0, 0.5);
                border: 1px solid rgba(255, 255, 255, 0.2);
            }

            .btn-primary:before {
                content: '';
                position: absolute;
                top: 0;
                left: -100%;
                width: 100%;
                height: 100%;
                background: linear-gradient(90deg, transparent, rgba(255, 255, 255, 0.4), transparent);
                transition: all 0.5s ease;
            }

            .btn-primary:hover:before {
                left: 100%;
            }

            .btn-primary:hover {
                transform: translateY(-4px);
                color: #000;
                text-decoration: none;
                box-shadow: 0 20px 40px -10px rgba(255, 204, 0, 0.6);
            }

            .btn-secondary {
                background: rgba(255, 255, 255, 0.05);
                color: #fff;
                border: 1px solid rgba(255, 255, 255, 0.1);
            }

            .btn-secondary:hover {
                background: rgba(255, 255, 255, 0.1);
                color: #fff;
                border-color: rgba(255, 255, 255, 0.3);
                transform: translateY(-4px);
                text-decoration: none;
            }

            /* Premium Bento Grid Features */
            .features-grid {
                display: grid;
                grid-template-columns: repeat(auto-fit, minmax(320px, 1fr));
                gap: 24px;
                max-width: 1200px;
                width: 100%;
                padding: 0 20px;
                position: relative;
                z-index: 10;
            }

            .feature-card {
                background: rgba(17, 24, 39, 0.6);
                border: 1px solid rgba(255, 255, 255, 0.05);
                border-radius: 24px;
                padding: 40px 32px;
                text-align: left;
                position: relative;
                overflow: hidden;
                backdrop-filter: blur(20px);
                -webkit-backdrop-filter: blur(20px);
                transition: all 0.5s cubic-bezier(0.4, 0, 0.2, 1);
            }

            /* Gradient Border Mask effect */
            .feature-card::before {
                content: '';
                position: absolute;
                inset: 0;
                border-radius: 24px;
                padding: 2px;
                background: linear-gradient(135deg, rgba(255, 255, 255, 0.1), transparent 50%, rgba(255, 204, 0, 0.05));
                -webkit-mask: linear-gradient(#fff 0 0) content-box, linear-gradient(#fff 0 0);
                mask: linear-gradient(#fff 0 0) content-box, linear-gradient(#fff 0 0);
                -webkit-mask-composite: xor;
                mask-composite: exclude;
                pointer-events: none;
                transition: opacity 0.5s ease;
                opacity: 0.5;
            }

            .feature-card:hover {
                transform: translateY(-10px);
                background: rgba(17, 24, 39, 0.8);
                box-shadow: 0 30px 60px -15px rgba(0, 0, 0, 0.5), 0 0 40px -10px rgba(255, 204, 0, 0.15);
                border-color: rgba(255, 204, 0, 0.2);
            }

            .feature-card:hover::before {
                opacity: 1;
                background: linear-gradient(135deg, rgba(255, 204, 0, 0.5), transparent 60%, rgba(0, 163, 0, 0.2));
            }

            .icon-wrapper {
                width: 64px;
                height: 64px;
                border-radius: 16px;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 1.5rem;
                margin-bottom: 24px;
                background: rgba(255, 255, 255, 0.03);
                border: 1px solid rgba(255, 255, 255, 0.08);
                position: relative;
                transition: all 0.3s ease;
            }

            .feature-card:hover .icon-wrapper {
                transform: scale(1.1);
            }

            .icon-wrapper.gold {
                color: #f59e0b;
                box-shadow: inset 0 0 20px rgba(245, 158, 11, 0.1);
            }

            .icon-wrapper.blue {
                color: #3b82f6;
                box-shadow: inset 0 0 20px rgba(59, 130, 246, 0.1);
            }

            .icon-wrapper.green {
                color: #10b981;
                box-shadow: inset 0 0 20px rgba(16, 185, 129, 0.1);
            }

            .feature-card h3 {
                font-size: 1.4rem;
                font-weight: 700;
                color: #f9fafb;
                margin-bottom: 12px;
            }

            .feature-card p {
                font-size: 0.95rem;
                color: #9ca3af;
                line-height: 1.6;
                margin: 0;
            }

            /* Globals override Fix */
            .container.body-content hr {
                border-top-color: rgba(255, 255, 255, 0.1);
            }

            footer.footer-apu {
                background-color: #030712 !important;
                border-top: 1px solid rgba(255, 255, 255, 0.05);
                margin-top: 0;
            }

            /* Prepare elements for GSAP */
            .gs_reveal {
                visibility: hidden;
            }
        </style>
    </asp:Content>

    <asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="hero-section">
            <!-- Parallax APU Campus Image -->
            <div class="hero-bg"></div>
            <!-- Immersive Shadow Overlay -->
            <div class="hero-overlay"></div>

            <!-- Interactive Technology Constellation Network Canvas -->
            <canvas id="particle-canvas"></canvas>

            <div class="hero-content">
                <!-- Premium APU Badge -->
                <div class="university-badge gs_reveal">
                    <i class="fas fa-crown icon"></i>
                    <span>Premier Digital Tech University</span>
                </div>

                <!-- Epic Main Typography -->
                <h1 class="main-title gs_reveal">
                    Asia Pacific University<br />
                    <span class="text-gradient">Technology & Innovation</span>
                </h1>

                <!-- Official APU Tagline -->
                <p class="subtitle gs_reveal">
                    <span>Transforming Students into Professionals.</span> Experience world-class education with
                    cutting-edge technology and innovation in our award-winning tech ecosystem.
                </p>

                <!-- Actionable Glass Buttons -->
                <div class="action-group gs_reveal">
                    <% if (Session["UserId"]==null) { %>
                        <a href="Register.aspx" class="btn-glass btn-primary">
                            Join APU Hub <i class="fas fa-arrow-right" style="margin-left: 8px;"></i>
                        </a>
                        <a href="About.aspx" class="btn-glass btn-secondary">
                            <i class="fas fa-play-circle" style="margin-right: 8px;"></i> Discover Campus
                        </a>
                        <% } else { %>
                            <a href="<%: Session["Role"] !=null ? Session["Role"].ToString() : "Member"
                                %>/Dashboard.aspx" class="btn-glass btn-primary">
                                Launch Dashboard <i class="fas fa-arrow-right" style="margin-left: 8px;"></i>
                            </a>
                            <% } %>
                </div>

                <!-- Bento Block Features Grid -->
                <div class="features-grid">
                    <div class="feature-card gs_reveal">
                        <div class="icon-wrapper gold"><i class="fas fa-laptop-code"></i></div>
                        <h3>Digital Resources</h3>
                        <p>Access high-quality study materials, comprehensive lecture slides, and detailed analytics
                            instantly through our state-of-the-art platform.</p>
                    </div>
                    <div class="feature-card gs_reveal">
                        <div class="icon-wrapper blue"><i class="fas fa-chalkboard-teacher"></i></div>
                        <h3>Expert Tutoring</h3>
                        <p>Connect with highly qualified APU verified tutors. Schedule dynamic 1-on-1 sessions and
                            conquer complex modules globally.</p>
                    </div>
                    <div class="feature-card gs_reveal">
                        <div class="icon-wrapper green"><i class="fas fa-chart-line"></i></div>
                        <h3>Module Tracking</h3>
                        <p>Monitor your academic progression with real-time performance tracking and engaging,
                            module-specific interactive quizzes.</p>
                    </div>
                </div>
            </div>
        </div>
    </asp:Content>

    <asp:Content ID="ScriptsExtra" ContentPlaceHolderID="ScriptsContent" runat="server">
        <!-- GSAP Core for Animations -->
        <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.2/gsap.min.js"></script>

        <script>
            document.addEventListener('DOMContentLoaded', () => {

                // 1. GSAP Premium Staggered Reveals
                gsap.fromTo('.gs_reveal',
                    { y: 50, opacity: 0, autoAlpha: 0 },
                    { y: 0, opacity: 1, autoAlpha: 1, duration: 1.2, stagger: 0.15, ease: "power4.out", delay: 0.1 }
                );

                // 2. Interactive Tech Network Canvas (Lightweight Vanilla JS)
                const canvas = document.getElementById('particle-canvas');
                if (!canvas) return;

                const ctx = canvas.getContext('2d');
                let width, height;
                let particles = [];

                function resize() {
                    width = canvas.width = window.innerWidth;
                    height = canvas.height = window.innerHeight;
                }
                window.addEventListener('resize', resize);
                resize();

                class Particle {
                    constructor() {
                        this.x = Math.random() * width;
                        this.y = Math.random() * height;
                        this.vx = (Math.random() - 0.5) * 0.4;
                        this.vy = (Math.random() - 0.5) * 0.4;
                        this.radius = Math.random() * 2 + 1;
                        this.baseAlpha = Math.random() * 0.5 + 0.1;
                    }
                    update() {
                        this.x += this.vx;
                        this.y += this.vy;
                        // Bounce off edges smoothly
                        if (this.x < 0 || this.x > width) this.vx = -this.vx;
                        if (this.y < 0 || this.y > height) this.vy = -this.vy;
                    }
                    draw() {
                        ctx.beginPath();
                        ctx.arc(this.x, this.y, this.radius, 0, Math.PI * 2);
                        ctx.fillStyle = `rgba(255, 204, 0, ${this.baseAlpha})`;
                        ctx.fill();
                    }
                }

                // Create particles based on screen width to limit performance hit on mobile
                const particleCount = window.innerWidth > 768 ? 90 : 40;
                for (let i = 0; i < particleCount; i++) particles.push(new Particle());

                let mouse = { x: -1000, y: -1000 };
                window.addEventListener('mousemove', e => { mouse.x = e.clientX; mouse.y = e.clientY - 60; /* offset for nav */ });
                window.addEventListener('mouseout', () => { mouse.x = -1000; mouse.y = -1000; });

                function animate() {
                    ctx.clearRect(0, 0, width, height);

                    for (let i = 0; i < particles.length; i++) {
                        const p = particles[i];
                        p.update();
                        p.draw();

                        // Connect particles that are close together (networking effect)
                        for (let j = i + 1; j < particles.length; j++) {
                            const p2 = particles[j];
                            const dx = p.x - p2.x;
                            const dy = p.y - p2.y;
                            const dist = Math.sqrt(dx * dx + dy * dy);

                            if (dist < 130) {
                                ctx.beginPath();
                                ctx.strokeStyle = `rgba(255, 255, 255, ${0.12 - dist / 1083})`; /* fade out with distance */
                                ctx.lineWidth = 0.6;
                                ctx.moveTo(p.x, p.y);
                                ctx.lineTo(p2.x, p2.y);
                                ctx.stroke();
                            }
                        }

                        // Mouse interaction: lines connect to mouse and push particles slightly
                        const mouseDx = p.x - mouse.x;
                        const mouseDy = p.y - mouse.y;
                        const mouseDist = Math.sqrt(mouseDx * mouseDx + mouseDy * mouseDy);
                        if (mouseDist < 180) {
                            ctx.beginPath();
                            ctx.strokeStyle = `rgba(255, 204, 0, ${0.3 - mouseDist / 600})`;
                            ctx.lineWidth = 1;
                            ctx.moveTo(p.x, p.y);
                            ctx.lineTo(mouse.x, mouse.y);
                            ctx.stroke();

                            // Mild physics repulsion
                            p.x += mouseDx * 0.01;
                            p.y += mouseDy * 0.01;
                        }
                    }
                    requestAnimationFrame(animate);
                }
                animate();

                // 3. Subtle Parallax effect on the background image following mouse
                if (window.innerWidth > 768) {
                    const bg = document.querySelector('.hero-bg');
                    window.addEventListener('mousemove', (e) => {
                        const x = (e.clientX / window.innerWidth - 0.5) * 30; // 30px max movement
                        const y = (e.clientY / window.innerHeight - 0.5) * 30;
                        gsap.to(bg, { x: -x, y: -y, duration: 1.5, ease: 'power2.out' });
                    });
                }
            });
        </script>
    </asp:Content>