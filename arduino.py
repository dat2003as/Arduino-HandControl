import cv2
from cvzone.HandTrackingModule import HandDetector
import serial
import time
import math

# Mở kết nối nối tiếp với cổng COM4 với tốc độ baud 9600
ser = serial.Serial('COM4', 9600)
time.sleep(2)  # Chờ 2 giây để đảm bảo kết nối được thiết lập

# Khởi tạo video capture từ webcam
cap = cv2.VideoCapture(0)
cap.set(3, 1080)  # Đặt chiều rộng khung hình thành 1080
cap.set(4, 720)   # Đặt chiều cao khung hình thành 720

# Tạo đối tượng HandDetector từ cvzone để phát hiện bàn tay
detector = HandDetector(detectionCon=0.8, maxHands=2)
prev_fingerCount = -1  # Biến để lưu số lượng ngón tay trước đó
prev_brightness = -1   # Biến để lưu độ sáng trước đó
brightness = 0         # Biến để lưu độ sáng hiện tại

while True:
    success, img = cap.read()  # Đọc khung hình từ webcam
    hands, img = detector.findHands(img)  # Phát hiện bàn tay trong khung hình

    if hands:
        right_hand_detected = False
        left_hand_detected = False

        for hand in hands:
            lmList = hand['lmList']  # Lấy danh sách các điểm mốc trên bàn tay

            if hand["type"] == "Right":
                right_hand_detected = True
                fingers = detector.fingersUp(hand)  # Kiểm tra các ngón tay đang giơ lên
                fingerCount = sum(fingers)  # Đếm số lượng ngón tay đang giơ lên

                if fingerCount != prev_fingerCount:
                    ser.write(f"F{fingerCount}\n".encode())  # Gửi số lượng ngón tay qua nối tiếp
                    prev_fingerCount = fingerCount

                # Nếu số ngón tay giơ lên là 0
                if fingerCount == 0:
                    brightness = 0
                    ser.write(f"B{brightness}\n".encode())  # Gửi độ sáng bằng 0 qua nối tiếp
                    prev_brightness = brightness

            elif hand["type"] == "Left":
                left_hand_detected = True
                if len(lmList) >= 8:
                    thumb_tip = lmList[4]  # Lấy tọa độ đầu ngón cái
                    index_tip = lmList[8]  # Lấy tọa độ đầu ngón trỏ

                    # Tính khoảng cách giữa đầu ngón cái và đầu ngón trỏ
                    distance = math.hypot(index_tip[0] - thumb_tip[0], index_tip[1] - thumb_tip[1])
                    brightness = int(min(max(distance / 1.5, 0), 255))  # Chuyển đổi khoảng cách thành độ sáng

                    if brightness != prev_brightness:
                        ser.write(f"B{brightness}\n".encode())  # Gửi độ sáng qua nối tiếp
                        prev_brightness = brightness

    # Hiển thị số lượng ngón tay và độ sáng trên khung hình
    cv2.putText(img, f"Fingers: {prev_fingerCount}",
                (50, 50), cv2.FONT_HERSHEY_PLAIN, 3, (255, 0, 0), 3)
    cv2.putText(img, f"Brightness: {brightness}",
                (50, 100), cv2.FONT_HERSHEY_PLAIN, 3, (255, 0, 0), 3)
    cv2.imshow("Hand Tracking", img)  # Hiển thị khung hình với thông tin lên màn hình
    key = cv2.waitKey(1)
    if key == 27:  # Nếu nhấn phím ESC, thoát khỏi vòng lặp
        break
    time.sleep(0.01)  # Chờ 10ms để giảm tải CPU

ser.close()  # Đóng kết nối nối tiếp
cap.release()  # Giải phóng video capture
cv2.destroyAllWindows()  # Đóng tất cả cửa sổ OpenCV
