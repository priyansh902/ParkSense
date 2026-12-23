#pragma once

#include <cstdint>
#include "ParkingZoneEvaluator.h"
#include "config.h"

namespace ParkSense {

/**
 * @brief Non-blocking millis()-driven controller for the PWM LED and BC547 active buzzer.
 *
 * Zone behaviors:
 * - SAFE         : LED OFF, Buzzer OFF
 * - CAUTION      : LED OFF, Buzzer slow intermittent beep (500 ms toggle)
 * - WARNING      : LED PWM linearly mapped (1..255, clamped), Buzzer fast beep (150 ms toggle)
 * - DANGER       : LED full brightness (255), Buzzer continuous ON
 * - SENSOR_ERROR : Synchronized LED (255/0) + Buzzer (ON/OFF) fault blink every 1000 ms
 */
class AlertController {
public:
    AlertController(
        uint8_t ledPin = Config::Pins::LED_PWM,
        uint8_t buzzerPin = Config::Pins::BUZZER_CTRL
    );

    void begin();
    void update(ParkingZone zone, float distanceCm, uint32_t nowMs);

    uint8_t currentLedDuty() const { return currentLedDuty_; }
    bool isBuzzerActive() const { return buzzerActive_; }

    static uint8_t computeWarningLedDuty(float distanceCm);

private:
    void setLedDuty(uint8_t duty);
    void setBuzzer(bool active);
    void resetOutputs(uint32_t nowMs);

    uint8_t ledPin_;
    uint8_t buzzerPin_;

    ParkingZone activeZone_;
    uint32_t lastToggleMs_;
    uint8_t currentLedDuty_;
    bool buzzerActive_;
    bool faultPhaseOn_;
};

}  // namespace ParkSense
