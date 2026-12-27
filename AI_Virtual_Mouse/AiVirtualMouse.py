import cv2
import numpy as np
import MouseHandModule as htm
import time
import autopy

##########################
wCam, hCam = 640, 480
frameR = 100  # Frame Reduction
somoothing = 7
#########################
# 

pTime = 0
plocX, plocY = 0, 0
clocX, clocY = 0, 0
cap = cv2.VideoCapture(0)
cap.set(3, wCam)
cap.set(4, hCam)

detector = htm.handDetector(maxHands=1)
ws, hs = autopy.screen.size()
print(ws, hs)

while True:
    # step 1: Find hand Landmarks
    success, img = cap.read()
    img = detector.findHands(img)
    lmList, bbox = detector.findPosition(img)




    #step 2: Get the tip of the index and middle fingers 
    if len(lmList) != 0:
        x1, y1 = lmList[8][1:]  # Index Finger
        x2, y2 = lmList[12][1:]  # Middle Finger
        # print(x1, y1, x2, y2)



    #step 3: check wihch finger are up 
    fingers = detector.fingersUp()
    cv2.rectangle(img, (frameR, frameR),(wCam - frameR, hCam - frameR), (255, 0, 255), 2)
    

    #step 4: Only Index Finger : Moving Mode
    if fingers[1] == 1 and fingers[2] == 0:
        
        
        # step 5: convert coordinates
        x3 = np.interp(x1, (frameR, wCam - frameR), (0, ws))  
        y3 = np.interp(y1, (frameR, hCam - frameR), (0, hs))


        #step 6: Smoothen Values
        clocX = plocX + (x3 - plocX) / somoothing
        clocY = plocY + (y3 - plocY) / somoothing

        # #step 7: Move Mouse

        autopy.mouse.move(ws - clocX, clocY)
        cv2.circle(img, (x1, y1), 15, (255, 0, 255), cv2.FILLED)  
        plocX, plocY = clocX, clocY  


    #step 8: Both Index and middle fingers are up : Clicking Mode
    if fingers[1] == 1 and fingers[2] == 1:

        #step 9: Find distance between fingers
        length, img, lienInfo = detector.findDistance(8, 12, img)
        print(length)


        #step 10: Click mouse if distance short
        if length < 40:
            cv2.circle(img, (lienInfo[4], lienInfo[5]), 
                       15, (0, 255, 0), cv2.FILLED)
            autopy.mouse.click()

        


    #step 11: Frame Rate

    cTime = time.time()
    fps = 1 / (cTime - pTime)
    pTime = cTime
    cv2.putText(img, str(int(fps)), (20, 50), cv2.FONT_HERSHEY_PLAIN, 3,
                (255, 0, 0), 3) 
    #Step 12: Display

    cv2.imshow("Image", img)
    cv2.waitKey(1)
