# My Projects

Projects in computer vision, game development and web development, by Nasir Zayid, AI student.

## 1. AI Virtual Mouse
Control the mouse with your hand through a webcam.

- **Index finger up:** move the cursor
- **Index and middle fingers up, pinched together:** click

**Built with:** Python, OpenCV, MediaPipe, NumPy, AutoPy

**Run it:**
```
cd AI_Virtual_Mouse
pip install -r requirements.txt
python AiVirtualMouse.py
```
Press Ctrl + C in the terminal to stop. The first run downloads the hand tracking model, so you need internet.

## 2. Gesture Volume and Brightness Control
Change your computer's volume and brightness by moving your thumb and index finger apart.

- **Left hand:** volume
- **Right hand:** screen brightness
- **Pinky down:** adjust the level
- **Pinky up:** lock the level
- **Q:** quit

**Built with:** Python, OpenCV, MediaPipe, NumPy, pycaw, screen-brightness-control (Windows)

**Run it:**
```
cd Gesture_Volume_Control
pip install -r requirements.txt
python volume_control.py
```
The first run downloads the hand tracking model, so you need internet.

## 3. Christmas Warrior (G13 group assignment)
A 2D platform game with three levels. Jack must save Santa's village from invading monsters.

**Built with:** Python, Pygame

**Try Level 1:**
```
pip install pygame
cd "G13_ISE_Assignment_Game/Game/Level 1"
python Level1.py
```

**Controls:** A/D or arrow keys to move, Space to jump, X or F to attack, P to pause

## 4. APU Digital Learning Hub
A web platform where students study with AI quizzes and flashcards, book tutors and join live video sessions. It has separate areas for students, tutors and admins.

**Built with:** C#, ASP.NET Web Forms, SQL Server, HTML, CSS, JavaScript, Bootstrap

[See the full description and setup steps](APU_Learning_Hub/README.md)
