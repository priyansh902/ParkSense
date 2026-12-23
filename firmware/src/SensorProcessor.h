#pragma once

#include <cstdint>
#include "config.h"

namespace ParkSense {

/**
 * @brief Result of a single ultrasonic sensor measurement cycle.
 */
struct SensorMeasurement {
    bool valid;                 // True if a valid, in-range echo was measured (and recovered if previously faulted)
    float distanceCm;           // Median-filtered distance (cm), or INVALID_DISTANCE_CM when !valid
    float rawDistanceCm;        // Unfiltered distance (cm), or INVALID_DISTANCE_CM when !valid
    bool sensorError;           // True while in SENSOR_ERROR (entered at MAX_CONSECUTIVE_ERRORS, exited at MIN_RECOVERY_SAMPLES)
    uint8_t consecutiveErrors;  // Number of consecutive invalid/timed-out measurements
};

/**
 * @brief Hardware-independent ultrasonic signal filtering and fault-recovery state machine.
 *
 * - Rejects out-of-range and invalid readings.
 * - Maintains a median filter over valid samples only.
 * - Enters SENSOR_ERROR after MAX_CONSECUTIVE_ERRORS (5) consecutive invalid readings and clears stale samples.
 * - Requires MIN_RECOVERY_SAMPLES (3) consecutive valid readings to exit SENSOR_ERROR.
 * - Resets recovery progress and partial samples if an invalid reading occurs during recovery.
 */
class SensorProcessor {
public:
    SensorProcessor();

    void reset();
    void resetFilter();

    SensorMeasurement processSample(float rawDistanceCm);

    bool isInErrorState() const { return inErrorState_; }
    uint8_t consecutiveErrors() const { return consecutiveErrors_; }
    uint8_t recoveryValidCount() const { return recoveryValidCount_; }
    uint8_t validSampleCount() const { return validSampleCount_; }

private:
    static bool isValidRange(float distanceCm);
    void pushValidSample(float distanceCm);
    float computeMedian() const;

    float sampleBuffer_[Config::Filtering::MEDIAN_SAMPLE_COUNT];
    uint8_t bufferIndex_;
    uint8_t validSampleCount_;
    uint8_t consecutiveErrors_;
    bool inErrorState_;
    uint8_t recoveryValidCount_;
};

}  // namespace ParkSense
