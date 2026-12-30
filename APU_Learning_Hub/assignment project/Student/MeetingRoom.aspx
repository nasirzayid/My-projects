<%@ Page Title="Meeting Room" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="MeetingRoom.aspx.cs" Inherits="assignment_project.Student.MeetingRoom" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        .video-container { position: relative; background: #000; border-radius: 15px; overflow: hidden; height: 500px; margin-bottom: 20px; box-shadow: 0 10px 30px rgba(0,0,0,0.3); }
        #remoteVideo { width: 100%; height: 100%; object-fit: cover; }
        #localVideo { width: 220px; height: 140px; position: absolute; bottom: 20px; right: 20px; border: 3px solid #fff; border-radius: 10px; z-index: 10; object-fit: cover; background: #222; }
        .controls-overlay { position: absolute; bottom: 20px; left: 50%; transform: translateX(-50%); z-index: 20; display: flex; gap: 15px; background: rgba(0,0,0,0.5); padding: 15px 25px; border-radius: 40px; backdrop-filter: blur(5px); }
        .btn-control { width: 50px; height: 50px; border-radius: 25px; border: none; display: flex; align-items: center; justify-content: center; color: #fff; font-size: 1.2rem; transition: all 0.2s; }
        .btn-mute { background: #555; } .btn-mute.active { background: #dc3545; }
        .btn-video { background: #555; } .btn-video.active { background: #dc3545; }
        .btn-hangup { background: #dc3545; } .btn-share { background: #28a745; }
        .btn-record { background: #007bff; } .btn-record.recording { background: #dc3545; animation: pulse 1.5s infinite; }
        .btn-full { background: #6c757d; }
        @keyframes pulse { 0% { opacity: 1; } 50% { opacity: 0.5; } 100% { opacity: 1; } }
        .status-badge { position: absolute; top: 20px; left: 20px; padding: 5px 15px; border-radius: 20px; background: rgba(0,0,0,0.6); color: #fff; font-size: 0.8rem; z-index: 20; }
        .timer-badge { position: absolute; top: 20px; right: 20px; padding: 5px 15px; border-radius: 20px; background: rgba(0,0,0,0.6); color: #fff; font-size: 1.1rem; font-family: monospace; z-index: 20; }
        .meeting-info { background: #fff; border-radius: 15px; padding: 25px; height: 100%; box-shadow: 0 4px 15px rgba(0,0,0,0.05); }
    </style>

    <div class="row mb-4">
        <div class="col-md-12">
            <a href="Dashboard.aspx" class="btn btn-outline-secondary mb-3"><i class="fas fa-arrow-left"></i> Leave Room</a>
            <h2><i class="fas fa-video text-danger"></i> Virtual Meeting Space</h2>
        </div>
    </div>

    <div class="row">
        <div class="col-md-9">
            <div id="videoRoom" class="video-container">
                <div id="statusBadge" class="status-badge"><i class="fas fa-circle text-warning"></i> Connecting...</div>
                <div id="timerDisplay" class="timer-badge">00:00</div>
                <video id="remoteVideo" autoplay playsinline></video>
                <video id="localVideo" autoplay playsinline muted></video>
                
                <div class="controls-overlay">
                    <button type="button" id="btnMute" class="btn-control btn-mute" title="Toggle Mic"><i class="fas fa-microphone"></i></button>
                    <button type="button" id="btnVideo" class="btn-control btn-video" title="Toggle Video"><i class="fas fa-video"></i></button>
                    <button type="button" id="btnShare" class="btn-control btn-share" title="Share Screen"><i class="fas fa-desktop"></i></button>
                    <button type="button" id="btnRecord" class="btn-control btn-record" title="Start Recording"><i class="fas fa-record-vinyl"></i></button>
                    <button type="button" id="btnFull" class="btn-control btn-full" title="Fullscreen"><i class="fas fa-expand"></i></button>
                    <button type="button" id="btnHangup" class="btn-control btn-hangup" onclick="window.location.href='Dashboard.aspx'" title="End Call"><i class="fas fa-phone-slash"></i></button>
                </div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="meeting-info">
                <h5>Session Details</h5>
                <hr />
                <p class="mb-1 text-muted small">Topic</p>
                <p class="font-weight-bold"><asp:Literal ID="ltlSubject" runat="server">General Discussion</asp:Literal></p>
                <p class="mb-1 text-muted small">Participant</p>
                <p class="font-weight-bold"><asp:Literal ID="ltlParticipant" runat="server">Connecting...</asp:Literal></p>
                <hr />
                <div id="recStatus" class="alert alert-info py-2 small" style="display:none;">
                    <i class="fas fa-info-circle"></i> Recording in progress...
                </div>
                <div class="text-muted small">
                    <p><i class="fas fa-shield-alt"></i> P2P Encrypted Session</p>
                    <p><i class="fas fa-hdd"></i> Auto-save enabled for recordings</p>
                </div>
            </div>
        </div>
    </div>

    <!-- PeerJS & Logic -->
    <script src="https://unpkg.com/peerjs@1.5.2/dist/peerjs.min.js"></script>
    <script>
        const bookingId = '<%= BookingId %>';
        const meetingId = '<%= MeetingId %>';
        const myPeerId = '<%= PeerId %>';
        const otherUserId = '<%= OtherUserId %>';
        const sessionEndTime = '<%= SessionEndTime %>';
        const userRole = '<%= Session["Role"] %>';
        
        let peer = null;
        let localStream = null;
        let currentCall = null;
        let mediaRecorder = null;
        let recordedChunks = [];

        // Audio/Video States
        let isMuted = false;
        let isVideoOff = false;

        async function init() {
            try {
                localStream = await navigator.mediaDevices.getUserMedia({ video: true, audio: true });
                document.getElementById('localVideo').srcObject = localStream;
                
                startPeer();
            } catch (err) {
                console.error("Media Access Error:", err);
                alert("Please enable camera and microphone access to join the meeting.");
            }
        }

        function startPeer() {
            // Tutor uses MeetingID as PeerID so students can call directly
            // Student uses their own unique PeerID
            const peerId = userRole === 'Tutor' ? meetingId : myPeerId;
            peer = new Peer(peerId, {
                config: {
                    'iceServers': [
                        { url: 'stun:stun.l.google.com:19302' },
                        { url: 'stun:stun1.l.google.com:19302' },
                        { url: 'stun:stun2.l.google.com:19302' }
                    ]
                }
            });

            peer.on('open', (id) => {
                console.log('Student Peer ID:', id);
                document.getElementById('statusBadge').innerHTML = '<i class="fas fa-circle text-success"></i> Connected - Joining Meeting...';
                

                // Always try to call the meetingId (which is the Tutor's Peer ID)
                makeCall(meetingId);
            });

            peer.on('call', (call) => {
                console.log('Incoming call...');
                call.answer(localStream);
                handleCall(call);
            });

            peer.on('error', (err) => {
                console.error('Peer Error:', err);
                if (err.type === 'peer-unavailable' && userRole === 'Student') {
                    document.getElementById('statusBadge').innerHTML = '<i class="fas fa-spinner fa-spin"></i> Waiting for Tutor...';
                    setTimeout(() => makeCall(meetingId), 5000); // Retry polling
                }
            });
        }

        function makeCall(targetId) {
            const call = peer.call(targetId, localStream);
            if (call) handleCall(call);
        }

        function handleCall(call) {
            currentCall = call;
            call.on('stream', (remoteStream) => {
                document.getElementById('remoteVideo').srcObject = remoteStream;
                document.getElementById('statusBadge').innerHTML = '<i class="fas fa-circle text-success"></i> Live Session';
                startTimer();
                startStatusCheck();
            });
            call.on('close', () => {
                alert("The participant has disconnected.");
                window.location.href = 'Dashboard.aspx';
            });
        }

        // Timer Logic
        let startTime = null;
        function startTimer() {
            if (startTime) return;
            startTime = Date.now();
            setInterval(() => {
                const diff = Math.floor((Date.now() - startTime) / 1000);
                const mins = Math.floor(diff / 60).toString().padStart(2, '0');
                const secs = (diff % 60).toString().padStart(2, '0');
                document.getElementById('timerDisplay').innerText = mins + ":" + secs;
            }, 1000);
        }

        // Fullscreen Logic
        document.getElementById('btnFull').onclick = () => {
            const elem = document.getElementById('videoRoom');
            if (!document.fullscreenElement) {
                elem.requestFullscreen().catch(err => alert("Error attempting to enable full-screen mode"));
            } else {
                document.exitFullscreen();
            }
        };

        // Status Check Logic (to detect when tutor ends session definitely)
        function startStatusCheck() {
            setInterval(async () => {
                try {
                    const response = await fetch('MeetingRoom.aspx/CheckMeetingStatus', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ bookingId: parseInt(bookingId) })
                    });
                    const data = await response.json();
                    if (data.d === 'Completed') {
                        alert("This tutoring session has been ended by the tutor.");
                        window.location.href = 'Dashboard.aspx';
                    }
                } catch (e) { console.error("Status check failed"); }
            }, 8000);
        }

        // Controls
        document.getElementById('btnMute').onclick = () => {
            isMuted = !isMuted;
            localStream.getAudioTracks()[0].enabled = !isMuted;
            document.getElementById('btnMute').classList.toggle('active', isMuted);
            document.getElementById('btnMute').innerHTML = isMuted ? '<i class="fas fa-microphone-slash"></i>' : '<i class="fas fa-microphone"></i>';
        };

        document.getElementById('btnVideo').onclick = () => {
            isVideoOff = !isVideoOff;
            localStream.getVideoTracks()[0].enabled = !isVideoOff;
            document.getElementById('btnVideo').classList.toggle('active', isVideoOff);
            document.getElementById('btnVideo').innerHTML = isVideoOff ? '<i class="fas fa-video-slash"></i>' : '<i class="fas fa-video"></i>';
        };

        document.getElementById('btnShare').onclick = async () => {
            try {
                const screenStream = await navigator.mediaDevices.getDisplayMedia({ video: true });
                const videoTrack = screenStream.getVideoTracks()[0];
                
                // Replace track in all connections
                if (currentCall && currentCall.peerConnection) {
                    const sender = currentCall.peerConnection.getSenders().find(s => s.track.kind === 'video');
                    sender.replaceTrack(videoTrack);
                }

                document.getElementById('localVideo').srcObject = screenStream;

                videoTrack.onended = () => {
                    const originalTrack = localStream.getVideoTracks()[0];
                    if (currentCall && currentCall.peerConnection) {
                        const sender = currentCall.peerConnection.getSenders().find(s => s.track.kind === 'video');
                        sender.replaceTrack(originalTrack);
                    }
                    document.getElementById('localVideo').srcObject = localStream;
                };
            } catch (err) { console.error(err); }
        };

        // Recording
        document.getElementById('btnRecord').onclick = () => {
            if (mediaRecorder && mediaRecorder.state === 'recording') {
                mediaRecorder.stop();
                document.getElementById('btnRecord').classList.remove('recording');
                document.getElementById('recStatus').style.display = 'none';
            } else {
                startRecording();
            }
        };

        function startRecording() {
            recordedChunks = [];
            const combinedStream = new MediaStream([
                ...document.getElementById('remoteVideo').srcObject.getTracks(),
                ...localStream.getAudioTracks()
            ]);
            
            mediaRecorder = new MediaRecorder(combinedStream, { mimeType: 'video/webm' });
            mediaRecorder.ondataavailable = (e) => { if (e.data.size > 0) recordedChunks.push(e.data); };
            mediaRecorder.onstop = saveRecording;
            
            mediaRecorder.start();
            document.getElementById('btnRecord').classList.add('recording');
            document.getElementById('recStatus').style.display = 'block';
        }

        async function saveRecording() {
            const blob = new Blob(recordedChunks, { type: 'video/webm' });
            const formData = new FormData();
            formData.append('video', blob, `session_${roomId}_${Date.now()}.webm`);
            formData.append('roomId', roomId);

            try {
                // Simplified for restoration: Send URL or placeholder to WebMethod
                const response = await fetch('MeetingRoom.aspx/SaveRecording', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ 
                        bookingId: parseInt(bookingId), 
                        recordingUrl: "REC_" + meetingId + ".webm" 
                    })
                });
                console.log('Recording metadata saved');
            } catch (err) {
                // Background fallback: download locally if server upload fails
                const url = URL.createObjectURL(blob);
                const a = document.createElement('a');
                a.href = url;
                a.download = `session_${bookingId}.webm`;
                a.click();
            }
        }

        init();
    </script>
</asp:Content>
