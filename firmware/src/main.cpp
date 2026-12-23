#include <Arduino.h>

void setup() {
    Serial.begin(115200);
    delay(100);
    Serial.println("========================================");
    Serial.println("ParkSense Smart Parking Assistance System");
    Serial.println("Firmware initialized - Phase 1 (Minimal)");
    Serial.println("========================================");
}

void loop() {
    // Sensor reading and BLE GATT communication will be implemented in later phases.
    delay(1000);
}
