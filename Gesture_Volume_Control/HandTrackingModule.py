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
        # Returns [[id, x, y], ...] for one hand, or [] if there is no hand
        lmList = []
        if handNo < len(self.hands):
            h, w = img.shape[:2]
            for id, p in enumerate(self.hands[handNo]):
                cx, cy = int(p.x * w), int(p.y * h)
                lmList.append([id, cx, cy])
                if draw:
                    cv2.circle(img, (cx, cy), 7, (255, 0, 255), cv2.FILLED)
        return lmList
