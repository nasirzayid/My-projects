# Gesture Volume Control

Control the Windows volume with your hand and a webcam. Built while following a video tutorial.

## Install

```
python -m pip install -r requirements.txt
```

## Run

```
python volume_control.py
```

The first run needs the internet, because it downloads the MediaPipe hand model.

## How to use

- **Pinky down:** move your thumb and index finger apart or together to change the volume (green dots).
- **Pinky up:** the volume is locked (purple dots).
- **Quit:** click the video window and press `q`.

If the camera does not open, change the `0` in `cv2.VideoCapture(0)` to `1`.

## Files

- `volume_control.py`: the main program
- `HandTrackingModule.py`: finds the hand and its 21 points
