import cv2
import time
import numpy as np
import HandTrackingModule as htm
import math
import screen_brightness_control as sbc
from pycaw.pycaw import AudioUtilities

wCm, hCm = 1280, 720
cap = cv2.VideoCapture(0)
cap.set(3, wCm)
cap.set(4, hCm)
pTime = 0

# If your left and right hands are swapped, change this to True
swapHands = False

detector = htm.handDetector(detectionCon=0.7)

devices = AudioUtilities.GetSpeakers()
volume = devices.EndpointVolume

# Start the bars at the computer's current volume and brightness
volPer = volume.GetMasterVolumeLevelScalar() * 100
try:
    briPer = sbc.get_brightness()[0]
    brightnessWorks = briPer is not None
except Exception as e:
    print("Brightness control is not available:", e)
    brightnessWorks = False
if not brightnessWorks:
    briPer = 0


def isLeftHand(lmList):
    # Uses the wrist and knuckles. The palm must face the camera
    ax, ay = lmList[5][1] - lmList[0][1], lmList[5][2] - lmList[0][2]
    bx, by = lmList[17][1] - lmList[0][1], lmList[17][2] - lmList[0][2]
    left = ax * by - ay * bx > 0
    return left != swapHands


while True:
    success, img = cap.read()
    if not success:
        print("Could not read from the camera")
        break

    img = detector.findHands(img)

    # Go through each hand the camera can see
    for handNo in range(len(detector.hands)):
        lmList = detector.findPosition(img, handNo, draw=False)

        x1, y1 = lmList[4][1], lmList[4][2]  # Thumb tip
        x2, y2 = lmList[8][1], lmList[8][2]  # Index finger tip
        cx, cy = (x1 + x2) // 2, (y1 + y2) // 2  # Center point

        # Distance between thumb and index finger
        length = math.hypot(x2 - x1, y2 - y1)

        # Pinky is down when its tip is lower than its middle joint
        pinkyDown = lmList[20][2] > lmList[18][2]

        if isLeftHand(lmList):
            # LEFT HAND = volume
            name = "Volume"
            if pinkyDown:
                # Hand range 50 - 300 becomes volume 0 - 100, in steps of 5
                volPer = np.interp(length, [50, 300], [0, 100])
                volPer = 5 * round(volPer / 5)
                volume.SetMasterVolumeLevelScalar(volPer / 100, None)
                color = (0, 255, 0)    # green = changing the volume
            else:
                color = (255, 0, 255)  # purple = volume locked
        else:
            # RIGHT HAND = screen brightness
            name = "Brightness"
            if pinkyDown and brightnessWorks:
                # Goes from 10 to 100, so the screen never gets too dark
                newBri = np.interp(length, [50, 300], [10, 100])
                newBri = 10 * round(newBri / 10)
                if newBri != briPer:   # only when it changes, because it is slow
                    briPer = newBri
                    try:
                        sbc.set_brightness(briPer)
                    except Exception as e:
                        print("Could not change the brightness:", e)
                color = (0, 255, 255)  # yellow = changing the brightness
            else:
                color = (255, 0, 255)  # purple = brightness locked

        cv2.circle(img, (x1, y1), 15, color, cv2.FILLED)
        cv2.circle(img, (x2, y2), 15, color, cv2.FILLED)
        cv2.line(img, (x1, y1), (x2, y2), color, 3)
        cv2.circle(img, (cx, cy), 15, color, cv2.FILLED)
        cv2.putText(img, name, (lmList[0][1] - 60, lmList[0][2] + 40), cv2.FONT_HERSHEY_PLAIN, 2, color, 3)

    # Volume bar (left side)
    volBar = np.interp(volPer, [0, 100], [400, 150])
    cv2.rectangle(img, (50, 150), (85, 400), (0, 255, 0), 3)
    cv2.rectangle(img, (50, int(volBar)), (85, 400), (255, 0, 0), cv2.FILLED)
    cv2.putText(img, f'{int(volPer)} %', (40, 450), cv2.FONT_HERSHEY_PLAIN, 2, (0, 155, 0), 3)

    # Brightness bar (right side)
    w = img.shape[1]
    briBar = np.interp(briPer, [0, 100], [400, 150])
    briText = f'{int(briPer)} %' if brightnessWorks else 'N/A'
    cv2.rectangle(img, (w - 85, 150), (w - 50, 400), (0, 255, 255), 3)
    cv2.rectangle(img, (w - 85, int(briBar)), (w - 50, 400), (0, 200, 255), cv2.FILLED)
    cv2.putText(img, briText, (w - 110, 450), cv2.FONT_HERSHEY_PLAIN, 2, (0, 200, 255), 3)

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
