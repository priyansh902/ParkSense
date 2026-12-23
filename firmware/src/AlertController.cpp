#include "AlertController.h"

#include <Arduino.h>

namespace ParkSense {

AlertController::AlertController(uint8_t ledPin, uint8_t buzzerPin)
    : ledPin_(ledPin),
      buzzerPin_(buzzerPin),
      activeZone_(ParkingZone::SAFE),
      lastToggleMs_(0),
      currentLedDuty_(Config::Actuators::LED_DUTY_OFF),
      buzzerActive_(false),
      faultPhaseOn_(false) {}

void AlertController::begin() {
    pinMode(buzzerPin_, OUTPUT);
    setBuzzer(false);

    ledcAttach(ledPin_, Config::Actuators::LED_PWM_FREQ_HZ, Config::Actuators::LED_PWM_RESOLUTION);
    setLedDuty(Config::Actuators::LED_DUTY_OFF);
    lastToggleMs_ = millis();
}

void AlertController::setLedDuty(uint8_t duty) {
    currentLedDuty_ = duty;
    ledcWrite(ledPin_, duty);
}

void AlertController::setBuzzer(bool active) {
    buzzerActive_ = active;
    digitalWrite(buzzerPin_, active ? HIGH : LOW);
}

void AlertController::resetOutputs(uint32_t nowMs) {
    lastToggleMs_ = nowMs;
    faultPhaseOn_ = false;
    setBuzzer(false);
    setLedDuty(Config::Actuators::LED_DUTY_OFF);
}

uint8_t AlertController::computeWarningLedDuty(float distanceCm) {
    const long scaledDistance = static_cast<long>(distanceCm * 10.0f);
    const long minDistScaled = static_cast<long>(Config::Thresholds::DANGER_DISTANCE_CM * 10.0f);
    const long maxDistScaled = static_cast<long>(Config::Thresholds::WARNING_DISTANCE_CM * 10.0f);

    long mapped = map(
        scaledDistance,
        minDistScaled,
        maxDistScaled,
        Config::Actuators::LED_DUTY_MAX,
        Config::Actuators::LED_DUTY_MIN_WARNING
    );

    mapped = constrain(
        mapped,
        static_cast<long>(Config::Actuators::LED_DUTY_MIN_WARNING),
        static_cast<long>(Config::Actuators::LED_DUTY_MAX)
    );

    return static_cast<uint8_t>(mapped);
}

void AlertController::update(ParkingZone zone, float distanceCm, uint32_t nowMs) {
    const bool zoneChanged = (zone != activeZone_);
    if (zoneChanged) {
        activeZone_ = zone;
        resetOutputs(nowMs);
    }

    switch (zone) {
        case ParkingZone::SAFE:
            setLedDuty(Config::Actuators::LED_DUTY_OFF);
            setBuzzer(false);
            break;

        case ParkingZone::CAUTION:
            setLedDuty(Config::Actuators::LED_DUTY_OFF);
            if (zoneChanged) {
                setBuzzer(true);
            } else if (static_cast<uint32_t>(nowMs - lastToggleMs_) >=
                       Config::Actuators::CAUTION_BEEP_INTERVAL_MS) {
                lastToggleMs_ = nowMs;
                setBuzzer(!buzzerActive_);
            }
            break;

        case ParkingZone::WARNING:
            if (distanceCm > Config::Sensor::INVALID_DISTANCE_CM) {
                setLedDuty(computeWarningLedDuty(distanceCm));
            }
            if (zoneChanged) {
                setBuzzer(true);
            } else if (static_cast<uint32_t>(nowMs - lastToggleMs_) >=
                       Config::Actuators::WARNING_BEEP_INTERVAL_MS) {
                lastToggleMs_ = nowMs;
                setBuzzer(!buzzerActive_);
            }
            break;

        case ParkingZone::DANGER:
            setLedDuty(Config::Actuators::LED_DUTY_MAX);
            setBuzzer(true);
            break;

        case ParkingZone::SENSOR_ERROR:
            if (zoneChanged) {
                faultPhaseOn_ = true;
                setLedDuty(Config::Actuators::LED_DUTY_MAX);
                setBuzzer(true);
            } else if (static_cast<uint32_t>(nowMs - lastToggleMs_) >=
                       Config::Actuators::ERROR_BLINK_INTERVAL_MS) {
                lastToggleMs_ = nowMs;
                faultPhaseOn_ = !faultPhaseOn_;
                setLedDuty(faultPhaseOn_ ? Config::Actuators::LED_DUTY_MAX
                                         : Config::Actuators::LED_DUTY_OFF);
                setBuzzer(faultPhaseOn_);
            }
            break;
    }
}

}  // namespace ParkSense
