const int potPin = A0;         
const int startButtonPin = 2;  
const int jumpButtonPin = 3;   

void setup() {
  Serial.begin(9600);

  pinMode(startButtonPin, INPUT_PULLUP);
  pinMode(jumpButtonPin, INPUT_PULLUP);
}

void loop() {
  int potValue = analogRead(potPin);

  bool startPressed = digitalRead(startButtonPin) == LOW;
  bool jumpPressed = digitalRead(jumpButtonPin) == LOW;

  Serial.print(potValue);
  Serial.print(", ");
  Serial.print(startPressed ? "PRESSED" : "released");
  Serial.print(", ");
  Serial.println(jumpPressed ? "PRESSED" : "released");

  delay(10);
}



