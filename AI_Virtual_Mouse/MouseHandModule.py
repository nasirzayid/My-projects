import math
import os
import time
import urllib.request

import cv2
import mediapipe as mp
from mediapipe.tasks import python as mp_python
from mediapipe.tasks.python import vision

MODEL_URL = ("https://storage.googleapis.com/mediapipe-models/hand_landmarker/"
             "hand_landmarker/float16/1/hand_landmarker.task")
MODEL_PATH = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                          "hand_landmarker.task")


def _load_model():
    # Downloads the hand model the first time only
    if not os.path.exists(MODEL_PATH):
        print("Downloading hand model (first run only)...")
        urllib.request.urlretrieve(MODEL_URL, MODEL_PATH + ".part")
        os.replace(MODEL_PATH + ".part", MODEL_PATH)
    with open(MODEL_PATH, "rb") as f:
        return f.read()


class handDetector:
    def __init__(self, maxHands=2, detectionCon=0.5, trackCon=0.5):
        options = vision.HandLandmarkerOptions(
            base_options=mp_python.BaseOptions(model_asset_buffer=_load_model()),
            running_mode=vision.RunningMode.VIDEO,
            num_hands=maxHands,
            min_hand_detection_confidence=detectionCon,
            min_tracking_confidence=trackCon,
        )
        self.landmarker = vision.HandLandmarker.create_from_options(options)
        self.connections = vision.HandLandmarksConnections.HAND_CONNECTIONS
        self.hands = []
        self.lmList = []
        self.lastMs = 0

    def findHands(self, img, draw=True):
        imgRGB = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)
        mpImg = mp.Image(image_format=mp.ImageFormat.SRGB, data=imgRGB)

        # Each frame needs a later timestamp than the one before it
        self.lastMs = max(self.lastMs + 1, int(time.monotonic() * 1000))
        self.hands = self.landmarker.detect_for_video(mpImg, self.lastMs).hand_landmarks

        if draw:
            h, w = img.shape[:2]
            for hand in self.hands:
                pts = [(int(p.x * w), int(p.y * h)) for p in hand]
                for c in self.connections:
                    cv2.line(img, pts[c.start], pts[c.end], (0, 255, 0), 2)
                for p in pts:
                    cv2.circle(img, p, 5, (0, 0, 255), cv2.FILLED)
        return img

    def findPosition(self, img, handNo=0, draw=True):
        # Returns the points [[id, x, y], ...] and the box around the hand
        self.lmList = []
        bbox = []
        if handNo < len(self.hands):
            h, w = img.shape[:2]
            for id, p in enumerate(self.hands[handNo]):
                self.lmList.append([id, int(p.x * w), int(p.y * h)])

            xs = [p[1] for p in self.lmList]
            ys = [p[2] for p in self.lmList]
            bbox = [min(xs), min(ys), max(xs), max(ys)]
            if draw:
                cv2.rectangle(img, (bbox[0] - 20, bbox[1] - 20),
                              (bbox[2] + 20, bbox[3] + 20), (0, 255, 0), 2)
        return self.lmList, bbox

    def fingersUp(self):
        # Returns [thumb, index, middle, ring, pinky], 1 = up and 0 = down
        if not self.lmList:
            return [0, 0, 0, 0, 0]

        # Thumb is up when its tip is further from the pinky knuckle than its joint
        pinky = self.lmList[17][1:]
        thumb = math.dist(self.lmList[4][1:], pinky) > math.dist(self.lmList[3][1:], pinky)
        fingers = [int(thumb)]

        # The other fingers are up when the tip is higher than the middle joint
        for tip in (8, 12, 16, 20):
            fingers.append(int(self.lmList[tip][2] < self.lmList[tip - 2][2]))
        return fingers

    def findDistance(self, p1, p2, img, draw=True):
        # Returns the distance between two points, the image and the line's points
        x1, y1 = self.lmList[p1][1:]
        x2, y2 = self.lmList[p2][1:]
        cx, cy = (x1 + x2) // 2, (y1 + y2) // 2
        if draw:
            cv2.line(img, (x1, y1), (x2, y2), (255, 0, 255), 3)
            for p in ((x1, y1), (x2, y2), (cx, cy)):
                cv2.circle(img, p, 10, (255, 0, 255), cv2.FILLED)
        return math.hypot(x2 - x1, y2 - y1), img, [x1, y1, x2, y2, cx, cy]
