#pragma once

#include <cstdint>
#include "config.h"

namespace ParkSense {

enum class ParkingZone : uint8_t {
    SAFE = 0,
    CAUTION,
    WARNING,
    DANGER,
    SENSOR_ERROR
};

/**
 * @brief Converts ultrasonic measurements into parking zones with boundary hysteresis.
 *
 * Hysteresis policy (HYSTERESIS_CM = 2.0 cm):
 * - Approaching an obstacle (entering closer zones) uses nominal thresholds:
 *     SAFE -> CAUTION <= 50.0 cm
 *     CAUTION -> WARNING <= 30.0 cm
 *     WARNING -> DANGER <= 15.0 cm
 * - Moving away (exiting closer zones) requires clearing threshold + HYSTERESIS_CM:
 *     DANGER -> WARNING > 17.0 cm
 *     WARNING -> CAUTION > 32.0 cm
 *     CAUTION -> SAFE > 52.0 cm
 * - SENSOR_ERROR overrides all normal zones and recovers using nominal thresholds
 *   once valid measurements resume.
 */
class ParkingZoneEvaluator {
public:
    ParkingZoneEvaluator();

    ParkingZone evaluate(bool valid, float distanceCm, bool sensorError);
    ParkingZone currentZone() const { return currentZone_; }
    void reset();

    static const char* zoneToString(ParkingZone zone);

private:
    static ParkingZone classifyNominal(float distanceCm);

    ParkingZone currentZone_;
};

}  // namespace ParkSense
