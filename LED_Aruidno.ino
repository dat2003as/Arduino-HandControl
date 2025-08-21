int ledPins[] = {3, 5, 6, 9, 10}; 
int numLed = 5;
int fingerCount = 0;
int brightness = 255;

void setup() {
  for (int i = 0; i < numLed; i++) {
    pinMode(ledPins[i], OUTPUT);
    analogWrite(ledPins[i], 255); // Bật tất cả các đèn LED ban đầu
  }
  Serial.begin(9600);
}

void loop() {
  static String inputString = "";  // Một biến để lưu chuỗi nhập liệu
  static int prevFingerCount = -1;
  static int prevBrightness = -1;

  if (Serial.available() > 0) {
    char inChar = (char)Serial.read();  
    if (inChar == '\n') {  
      if (inputString.startsWith("F")) {  
        fingerCount = inputString.substring(1).toInt();
        if (fingerCount != prevFingerCount) {
          Serial.print("Finger Count: ");
          Serial.println(fingerCount); 
          for (int i = 0; i < numLed; i++) {
            if (i < fingerCount) {
              analogWrite(ledPins[i], 0);
            } else {
              analogWrite(ledPins[i], brightness); 
            }
          }
          prevFingerCount = fingerCount;
        }
      } else if (inputString.startsWith("B")) {  
        brightness = 255 - inputString.substring(1).toInt();
        Serial.print("Brightness: ");
        Serial.println(brightness); 
        for (int i = 0; i < numLed; i++) { 
          if (i < fingerCount) {
            analogWrite(ledPins[i], brightness); 
          }
          prevBrightness = brightness;

        }
      }
      inputString = ""; 
    } else {
      inputString += inChar;  
    }
  }
}
