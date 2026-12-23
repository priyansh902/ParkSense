#pragma once

#include <cstdint>
#include "SensorProcessor.h"
#include "config.h"

namespace ParkSense {

/**
 * @brief HC-SR04 ultrasonic distance sensor driver delegating filtering and recovery to SensorProcessor.
 *
 * Hardware notes:
 * - ECHO pin (GPIO 34) is input-only on ESP32 and must NEVER be configured as OUTPUT.
 * - Requires an external voltage divider on ECHO when using a 5 V HC-SR04 module.
 *
 * Blocking note:
 * - measureRawDistanceCm() uses Arduino pulseIn() with ECHO_TIMEOUT_US (worst-case 30 ms).
 */
class UltrasonicSensor {
public:
    UltrasonicSensor(
        uint8_t trigPin = Config::Pins::HC_SR04_TRIG,
        uint8_t echoPin = Config::Pins::HC_SR04_ECHO
    );

    void begin();
    SensorMeasurement read();
    void resetFilter();

private:
    float measureRawDistanceCm();

    uint8_t trigPin_;
    uint8_t echoPin_;
    SensorProcessor processor_;
};

}  // namespace ParkSense
