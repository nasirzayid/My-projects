import cv2
import time
import numpy as np
import HandTrackingModule as htm
import math
from pycaw.pycaw import AudioUtilities

wCm, hCm = 1280, 720
cap = cv2.VideoCapture(0)
cap.set(3, wCm)
cap.set(4, hCm)
pTime = 0

detector = htm.handDetector(detectionCon=0.7)

devices = AudioUtilities.GetSpeakers()
volume = devices.EndpointVolume

# Start the bar at the computer's current volume
volPer = volume.GetMasterVolumeLevelScalar() * 100

while True:
    success, img = cap.read()
    if not success:
        print("Could not read from the camera")
        break

    img = detector.findHands(img)
    lmList = detector.findPosition(img, draw=False)

    if len(lmList) != 0:
        x1, y1 = lmList[4][1], lmList[4][2]  # Thumb tip
        x2, y2 = lmList[8][1], lmList[8][2]  # Index finger tip
        cx, cy = (x1 + x2) // 2, (y1 + y2) // 2  # Center point

        # Distance between thumb and index finger
        length = math.hypot(x2 - x1, y2 - y1)

        # Pinky is down when its tip is lower than its middle joint
        pinkyDown = lmList[20][2] > lmList[18][2]

        if pinkyDown:
            # Hand range 50 - 300 becomes volume 0 - 100, in steps of 5
            volPer = np.interp(length, [50, 300], [0, 100])
            volPer = 5 * round(volPer / 5)
            volume.SetMasterVolumeLevelScalar(volPer / 100, None)
            color = (0, 255, 0)    # green = changing the volume
        else:
            color = (255, 0, 255)  # purple = volume locked

        cv2.circle(img, (x1, y1), 15, color, cv2.FILLED)
        cv2.circle(img, (x2, y2), 15, color, cv2.FILLED)
        cv2.line(img, (x1, y1), (x2, y2), color, 3)
        cv2.circle(img, (cx, cy), 15, color, cv2.FILLED)

    # Volume bar
    volBar = np.interp(volPer, [0, 100], [400, 150])
    cv2.rectangle(img, (50, 150), (85, 400), (0, 255, 0), 3)
    cv2.rectangle(img, (50, int(volBar)), (85, 400), (255, 0, 0), cv2.FILLED)
    cv2.putText(img, f'{int(volPer)} %', (40, 450), cv2.FONT_HERSHEY_PLAIN, 2, (0, 155, 0), 3)

    # FPS
    cTime = time.time()
    fps = 1 / (cTime - pTime)
    pTime = cTime
    cv2.putText(img, f'FPS: {int(fps)}', (20, 70), cv2.FONT_HERSHEY_PLAIN, 2, (255, 0, 0), 3)

    cv2.imshow("Img", img)
    if cv2.waitKey(1) & 0xFF == ord('q'):  # press q to quit
        break

cap.release()
cv2.destroyAllWindows()
