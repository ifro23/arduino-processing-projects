/*
  Plant Monitor - LCD Version (with pump-noise recovery)
  ---------------------------------------------------------
  Hardware:
    - Soil moisture sensor AOUT -> A0
    - 16x2 LCD: VSS->GND, VDD->5V, V0->pot wiper,
        RS->D7, RW->GND, E->D8, D4->D5, D5->D4, D6->D3, D7->D2,
        LED+->5V (via 220ohm), LED-->GND
    - RGB LED (COMMON ANODE): R->D11, G->D10, B->D9, common->5V
    - Pump via MOSFET gate -> D6 (1k gate resistor, flyback diode on pump)

  Type 's' in Serial Monitor (9600) to run the pump for 10 seconds.
  Best noise fix is separate pump power (shared ground); this code also
  refreshes the LCD after each pump run to clear any garbled characters.
*/

#include <LiquidCrystal.h>

// LiquidCrystal(RS, E, D4, D5, D6, D7)
LiquidCrystal lcd(7, 8, 5, 4, 3, 2);

// ---------- Pins ----------
const int SOIL_PIN  = A0;
const int PUMP_PIN  = 6;
const int RED_PIN   = 11;
const int GREEN_PIN = 10;
const int BLUE_PIN  = 9;

// ---------- Soil calibration (CALIBRATE THESE!) ----------
const int AIR_VALUE   = 600;
const int WATER_VALUE = 300;
const int GOOD_THRESHOLD = 40;

// ---------- Pump ----------
const unsigned long PUMP_DURATION = 10000UL;
bool pumpRunning = false;
unsigned long pumpStartTime = 0;

void setColor(int r, int g, int b) {
  analogWrite(RED_PIN, 255 - r);   // common anode: inverted
  analogWrite(GREEN_PIN, 255 - g);
  analogWrite(BLUE_PIN, 255 - b);
}

// Re-initialize the LCD (clears corruption from pump noise)
void resetLCD() {
  lcd.begin(16, 2);
  lcd.clear();
}

void setup() {
  Serial.begin(9600);

  pinMode(PUMP_PIN, OUTPUT);
  digitalWrite(PUMP_PIN, LOW);
  pinMode(RED_PIN, OUTPUT);
  pinMode(GREEN_PIN, OUTPUT);
  pinMode(BLUE_PIN, OUTPUT);
  setColor(0, 255, 0);

  lcd.begin(16, 2);
  lcd.setCursor(0, 0);
  lcd.print("Plant Monitor");
  lcd.setCursor(0, 1);
  lcd.print("Type s to water");

  Serial.println(F("Ready. Type 's' then Enter to run the pump for 10s."));
}

void loop() {
  int raw = analogRead(SOIL_PIN);
  int percent = map(raw, AIR_VALUE, WATER_VALUE, 0, 100);
  percent = constrain(percent, 0, 100);
  bool good = (percent >= GOOD_THRESHOLD);

  // --- start command ---
  if (Serial.available() > 0) {
    char c = Serial.read();
    if ((c == 's' || c == 'S') && !pumpRunning) {
      pumpRunning = true;
      pumpStartTime = millis();
      digitalWrite(PUMP_PIN, HIGH);
      Serial.println(F("Pump START (10s)"));
    }
  }

  // --- stop pump after 10s, then refresh the LCD ---
  if (pumpRunning && (millis() - pumpStartTime >= PUMP_DURATION)) {
    pumpRunning = false;
    digitalWrite(PUMP_PIN, LOW);
    Serial.println(F("Pump STOP"));
    delay(50);        // let the rail settle after the motor stops
    resetLCD();       // clear any garbled characters
  }

  // --- LED color ---
  if (pumpRunning)      setColor(0, 0, 255);   // blue while pumping
  else if (good)        setColor(0, 255, 0);   // green = good
  else                  setColor(255, 0, 0);   // red = dry

  // --- update LCD ---
  if (pumpRunning) {
    lcd.setCursor(0, 1);
    lcd.print("WATERING...     ");
  } else {
    lcd.setCursor(0, 0);
    lcd.print("Soil: ");
    lcd.print(percent);
    lcd.print("%   ");
    lcd.setCursor(0, 1);
    if (good) lcd.print("GOOD            ");
    else      lcd.print("BAD-needs water ");
  }

  Serial.print(F("raw="));
  Serial.print(raw);
  Serial.print(F("  percent="));
  Serial.println(percent);

  delay(300);
}