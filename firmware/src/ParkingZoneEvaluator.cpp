#include "ParkingZoneEvaluator.h"

namespace ParkSense {

ParkingZoneEvaluator::ParkingZoneEvaluator() : currentZone_(ParkingZone::SAFE) {}

void ParkingZoneEvaluator::reset() {
    currentZone_ = ParkingZone::SAFE;
}

ParkingZone ParkingZoneEvaluator::classifyNominal(float distanceCm) {
    if (distanceCm <= Config::Thresholds::DANGER_DISTANCE_CM) {
        return ParkingZone::DANGER;
    }
    if (distanceCm <= Config::Thresholds::WARNING_DISTANCE_CM) {
        return ParkingZone::WARNING;
    }
    if (distanceCm <= Config::Thresholds::SAFE_DISTANCE_CM) {
        return ParkingZone::CAUTION;
    }
    return ParkingZone::SAFE;
}

ParkingZone ParkingZoneEvaluator::evaluate(bool valid, float distanceCm, bool sensorError) {
    if (sensorError) {
        currentZone_ = ParkingZone::SENSOR_ERROR;
        return currentZone_;
    }

    if (!valid || distanceCm <= Config::Sensor::INVALID_DISTANCE_CM) {
        // Transient missed echo (below MAX_CONSECUTIVE_ERRORS): preserve current zone.
        return currentZone_;
    }

    const float safeExit = Config::Thresholds::SAFE_DISTANCE_CM + Config::Thresholds::HYSTERESIS_CM;
    const float warnExit = Config::Thresholds::WARNING_DISTANCE_CM + Config::Thresholds::HYSTERESIS_CM;
    const float dangerExit = Config::Thresholds::DANGER_DISTANCE_CM + Config::Thresholds::HYSTERESIS_CM;

    switch (currentZone_) {
        case ParkingZone::SENSOR_ERROR:
        case ParkingZone::SAFE:
            currentZone_ = classifyNominal(distanceCm);
            break;

        case ParkingZone::CAUTION:
            if (distanceCm <= Config::Thresholds::DANGER_DISTANCE_CM) {
                currentZone_ = ParkingZone::DANGER;
            } else if (distanceCm <= Config::Thresholds::WARNING_DISTANCE_CM) {
                currentZone_ = ParkingZone::WARNING;
            } else if (distanceCm > safeExit) {
                currentZone_ = ParkingZone::SAFE;
            }
            break;

        case ParkingZone::WARNING:
            if (distanceCm <= Config::Thresholds::DANGER_DISTANCE_CM) {
                currentZone_ = ParkingZone::DANGER;
            } else if (distanceCm > safeExit) {
                currentZone_ = ParkingZone::SAFE;
            } else if (distanceCm > warnExit) {
                currentZone_ = ParkingZone::CAUTION;
            }
            break;

        case ParkingZone::DANGER:
            if (distanceCm > safeExit) {
                currentZone_ = ParkingZone::SAFE;
            } else if (distanceCm > warnExit) {
                currentZone_ = ParkingZone::CAUTION;
            } else if (distanceCm > dangerExit) {
                currentZone_ = ParkingZone::WARNING;
            }
            break;
    }

    return currentZone_;
}

const char* ParkingZoneEvaluator::zoneToString(ParkingZone zone) {
    switch (zone) {
        case ParkingZone::SAFE:
            return "SAFE";
        case ParkingZone::CAUTION:
            return "CAUTION";
        case ParkingZone::WARNING:
            return "WARNING";
        case ParkingZone::DANGER:
            return "DANGER";
        case ParkingZone::SENSOR_ERROR:
            return "SENSOR_ERROR";
        default:
            return "UNKNOWN";
    }
}

}  // namespace ParkSense
