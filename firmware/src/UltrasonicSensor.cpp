#include "UltrasonicSensor.h"

#include <Arduino.h>

namespace ParkSense {

UltrasonicSensor::UltrasonicSensor(uint8_t trigPin, uint8_t echoPin)
    : trigPin_(trigPin), echoPin_(echoPin) {}

void UltrasonicSensor::begin() {
    pinMode(trigPin_, OUTPUT);
    digitalWrite(trigPin_, LOW);

    // GPIO 34 is input-only on ESP32; never configure echoPin_ as OUTPUT.
    pinMode(echoPin_, INPUT);
    processor_.reset();
}

void UltrasonicSensor::resetFilter() {
    processor_.resetFilter();
}

float UltrasonicSensor::measureRawDistanceCm() {
    digitalWrite(trigPin_, LOW);
    delayMicroseconds(Config::Sensor::TRIG_PRE_LOW_US);

    digitalWrite(trigPin_, HIGH);
    delayMicroseconds(Config::Sensor::TRIG_PULSE_HIGH_US);
    digitalWrite(trigPin_, LOW);

    // Worst-case blocking duration is Config::Sensor::ECHO_TIMEOUT_US (30,000 us = 30 ms).
    const unsigned long durationUs = pulseIn(echoPin_, HIGH, Config::Sensor::ECHO_TIMEOUT_US);
    if (durationUs == 0) {
        return Config::Sensor::INVALID_DISTANCE_CM;
    }

    return (static_cast<float>(durationUs) * Config::Sensor::SPEED_OF_SOUND_CM_US) / 2.0f;
}

SensorMeasurement UltrasonicSensor::read() {
    const float rawCm = measureRawDistanceCm();
    return processor_.processSample(rawCm);
}

}  // namespace ParkSense
