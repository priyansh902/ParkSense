#pragma once

#include <cstddef>
#include <cstdint>

/**
 * @file config.h
 * @brief Central hardware, sensor, threshold, and actuator configuration for ParkSense.
 *
 * Confirmed hardware assignments are derived from the verified Experiment 14 baseline
 * (priyansh902/ESP32_First_Project, branch exp14). Constants marked with
 * [NEEDS_HW_VALIDATION] are initial tuning defaults and should be validated on physical
 * hardware during integration.
 */

namespace ParkSense {
namespace Config {

// =============================================================================
// Hardware Pin Assignments (Confirmed from Experiment 14)
// =============================================================================
namespace Pins {
    constexpr uint8_t HC_SR04_TRIG = 18;  // Output: ultrasonic trigger pulse
    constexpr uint8_t HC_SR04_ECHO = 34;  // Input-only (3.3V logic): ultrasonic echo pulse
    constexpr uint8_t LED_PWM      = 23;  // Output (LEDC PWM): proximity indicator LED
    constexpr uint8_t BUZZER_CTRL  = 19;  // Output: active buzzer driver (BC547 NPN base)
}  // namespace Pins

// =============================================================================
// Ultrasonic Sensor Parameters
// =============================================================================
namespace Sensor {
    // Confirmed from Experiment 14
    constexpr uint32_t ECHO_TIMEOUT_US       = 30000;   // 30 ms (~514 cm theoretical max)
    constexpr float    SPEED_OF_SOUND_CM_US  = 0.0343f; // ~343 m/s at ~20 C
    constexpr uint32_t TRIG_PRE_LOW_US       = 2;       // Pre-trigger settle time
    constexpr uint32_t TRIG_PULSE_HIGH_US    = 10;      // HC-SR04 minimum 10 us trigger pulse

    // Timing & Error Handling [NEEDS_HW_VALIDATION]
    constexpr uint32_t SAMPLE_INTERVAL_MS    = 100;     // Initial sampling cadence (10 Hz)
    constexpr float    INVALID_DISTANCE_CM   = -1.0f;   // Sentinel for timeout / no echo
    constexpr float    MIN_VALID_DISTANCE_CM = 2.0f;    // HC-SR04 nominal minimum range
    constexpr float    MAX_VALID_DISTANCE_CM = 400.0f;  // HC-SR04 nominal maximum range
    constexpr uint8_t  MAX_CONSECUTIVE_ERRORS = 5;      // Consecutive invalid reads before SENSOR_ERROR
    constexpr uint8_t  MIN_RECOVERY_SAMPLES   = 3;      // Consecutive valid reads required to exit SENSOR_ERROR
}  // namespace Sensor

// =============================================================================
// Parking Zone Thresholds (cm) (Confirmed from Experiment 14)
// =============================================================================
// Zones:
//   SAFE    : distance > SAFE_DISTANCE_CM
//   CAUTION : WARNING_DISTANCE_CM < distance <= SAFE_DISTANCE_CM
//   WARNING : DANGER_DISTANCE_CM < distance <= WARNING_DISTANCE_CM
//   DANGER  : distance <= DANGER_DISTANCE_CM
namespace Thresholds {
    constexpr float SAFE_DISTANCE_CM    = 50.0f;
    constexpr float WARNING_DISTANCE_CM = 30.0f;
    constexpr float DANGER_DISTANCE_CM  = 15.0f;

    // Boundary stability [NEEDS_HW_VALIDATION]
    constexpr float HYSTERESIS_CM       = 2.0f;  // Deadband to prevent zone flicker at thresholds
}  // namespace Thresholds

// =============================================================================
// Filtering & Signal Conditioning [NEEDS_HW_VALIDATION]
// =============================================================================
namespace Filtering {
    constexpr uint8_t MEDIAN_SAMPLE_COUNT = 3;  // Odd window size for median spike rejection
}  // namespace Filtering

// =============================================================================
// Local Actuators (LED PWM & Active Buzzer) (Confirmed from Experiment 14)
// =============================================================================
namespace Actuators {
    // LED PWM (ESP32 LEDC)
    constexpr uint32_t LED_PWM_FREQ_HZ       = 5000;
    constexpr uint8_t  LED_PWM_RESOLUTION    = 8;     // 8-bit: duty range 0..255
    constexpr uint8_t  LED_DUTY_OFF          = 0;
    constexpr uint8_t  LED_DUTY_MIN_WARNING  = 1;
    constexpr uint8_t  LED_DUTY_MAX          = 255;

    // Active Buzzer (via BC547 NPN transistor stage)
    constexpr uint32_t CAUTION_BEEP_INTERVAL_MS = 500;
    constexpr uint32_t WARNING_BEEP_INTERVAL_MS = 150;

    // Sensor Fault Pattern [NEEDS_HW_VALIDATION]
    constexpr uint32_t ERROR_BLINK_INTERVAL_MS  = 1000; // Synchronized LED + buzzer fault cadence
}  // namespace Actuators

// =============================================================================
// Diagnostics & Serial Logging
// =============================================================================
namespace Logging {
    constexpr uint32_t SERIAL_BAUD_RATE     = 115200; // Confirmed from platformio.ini
    constexpr uint32_t SERIAL_LOG_INTERVAL_MS = 250;  // [NEEDS_HW_VALIDATION] Throttle serial output
}  // namespace Logging

// =============================================================================
// BLE GATT & Telemetry Protocol Configuration
// =============================================================================
namespace Ble {
    constexpr char     DEVICE_NAME[]                = "ParkSense";
    constexpr char     FIRMWARE_VERSION[]           = "0.4.2";
    constexpr char     HARDWARE_TARGET[]            = "esp32dev";
    constexpr char     SENSOR_MODEL[]               = "HC-SR04";
    constexpr uint8_t  PROTOCOL_VERSION             = 1;

    constexpr char     SERVICE_UUID[]               = "7a4b0001-6f3c-4d8e-9b2a-1e5f8c3d0000";
    constexpr char     TELEMETRY_CHAR_UUID[]        = "7a4b0002-6f3c-4d8e-9b2a-1e5f8c3d0000";
    constexpr char     DEVICE_INFO_CHAR_UUID[]      = "7a4b0003-6f3c-4d8e-9b2a-1e5f8c3d0000";
    constexpr char     THRESHOLD_CONFIG_CHAR_UUID[] = "7a4b0004-6f3c-4d8e-9b2a-1e5f8c3d0000";

    constexpr uint16_t PREFERRED_MTU                = 185;
    constexpr uint16_t DEFAULT_ATT_MTU              = 23;
    constexpr size_t   MAX_JSON_PAYLOAD_BYTES       = 128;
    constexpr size_t   BINARY_PAYLOAD_BYTES         = 14;
}  // namespace Ble

}  // namespace Config
}  // namespace ParkSense
