#pragma once

#include <cstddef>
#include <cstdint>
#include "ParkingZoneEvaluator.h"
#include "config.h"

namespace ParkSense {

/**
 * @brief Snapshot of live parking telemetry consumed by BLE serialization.
 */
struct TelemetrySnapshot {
    bool valid;
    float distanceCm;
    ParkingZone zone;
    uint8_t consecutiveErrors;
    uint32_t uptimeMs;
};

/**
 * @brief Hardware-independent telemetry serializer for JSON and 14-byte binary fallback.
 *
 * Binary Fallback Format (14 bytes, little-endian, fits within 20-byte default ATT MTU):
 *   [0]     uint8_t  protocolVersion (1)
 *   [1]     uint8_t  flags           (bit 0: ok [1=valid, 0=invalid]; bit 1: sensorError)
 *   [2]     uint8_t  zone            (0=SAFE, 1=CAUTION, 2=WARNING, 3=DANGER, 4=SENSOR_ERROR)
 *   [3]     uint8_t  consecutiveErrors
 *   [4..5]  int16_t  distanceTenthsCm (distance in 0.1 cm units, or -1 [0xFFFF] when ok == 0)
 *   [6..9]  uint32_t sequence
 *   [10..13] uint32_t uptimeMs
 */
class TelemetryFormatter {
public:
    TelemetryFormatter();

    uint32_t nextSequence();
    uint32_t currentSequence() const { return sequence_; }
    void resetSequence() { sequence_ = 0; }

    static size_t formatJson(const TelemetrySnapshot& snapshot,
                             uint32_t sequence,
                             char* outBuf,
                             size_t outBufSize);

    static size_t formatBinary(const TelemetrySnapshot& snapshot,
                               uint32_t sequence,
                               uint8_t* outBuf,
                               size_t outBufSize);

    static size_t formatDeviceInfoJson(char* outBuf, size_t outBufSize);
    static size_t formatThresholdConfigJson(char* outBuf, size_t outBufSize);

private:
    static bool isSnapshotValid(const TelemetrySnapshot& snapshot);

    uint32_t sequence_;
};

}  // namespace ParkSense
