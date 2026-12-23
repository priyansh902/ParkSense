#include "TelemetryFormatter.h"

#include <cmath>
#include <cstdio>
#include <cstdlib>

namespace ParkSense {

TelemetryFormatter::TelemetryFormatter() : sequence_(0) {}

uint32_t TelemetryFormatter::nextSequence() {
    ++sequence_;
    return sequence_;
}

bool TelemetryFormatter::isSnapshotValid(const TelemetrySnapshot& snapshot) {
    return snapshot.valid &&
           (snapshot.zone != ParkingZone::SENSOR_ERROR) &&
           (snapshot.distanceCm > Config::Sensor::INVALID_DISTANCE_CM);
}

size_t TelemetryFormatter::formatJson(const TelemetrySnapshot& snapshot,
                                      uint32_t sequence,
                                      char* outBuf,
                                      size_t outBufSize) {
    if (outBuf == nullptr || outBufSize == 0) {
        return 0;
    }

    const bool ok = isSnapshotValid(snapshot);
    const uint8_t zoneCode = static_cast<uint8_t>(snapshot.zone);

    int written = 0;
    if (ok) {
        const long tenths = std::lround(static_cast<double>(snapshot.distanceCm) * 10.0);
        const long whole = tenths / 10;
        const long frac = std::labs(tenths % 10);
        written = std::snprintf(
            outBuf,
            outBufSize,
            "{\"v\":%u,\"d\":%ld.%ld,\"z\":%u,\"ok\":1,\"err\":%u,\"seq\":%lu,\"ms\":%lu}",
            static_cast<unsigned>(Config::Ble::PROTOCOL_VERSION),
            whole,
            frac,
            static_cast<unsigned>(zoneCode),
            static_cast<unsigned>(snapshot.consecutiveErrors),
            static_cast<unsigned long>(sequence),
            static_cast<unsigned long>(snapshot.uptimeMs)
        );
    } else {
        written = std::snprintf(
            outBuf,
            outBufSize,
            "{\"v\":%u,\"d\":null,\"z\":%u,\"ok\":0,\"err\":%u,\"seq\":%lu,\"ms\":%lu}",
            static_cast<unsigned>(Config::Ble::PROTOCOL_VERSION),
            static_cast<unsigned>(zoneCode),
            static_cast<unsigned>(snapshot.consecutiveErrors),
            static_cast<unsigned long>(sequence),
            static_cast<unsigned long>(snapshot.uptimeMs)
        );
    }

    if (written < 0 || static_cast<size_t>(written) >= outBufSize) {
        return 0;
    }
    return static_cast<size_t>(written);
}

size_t TelemetryFormatter::formatBinary(const TelemetrySnapshot& snapshot,
                                        uint32_t sequence,
                                        uint8_t* outBuf,
                                        size_t outBufSize) {
    if (outBuf == nullptr || outBufSize < Config::Ble::BINARY_PAYLOAD_BYTES) {
        return 0;
    }

    const bool ok = isSnapshotValid(snapshot);
    const bool isError = (snapshot.zone == ParkingZone::SENSOR_ERROR);
    const uint8_t flags = static_cast<uint8_t>((ok ? 0x01U : 0x00U) | (isError ? 0x02U : 0x00U));

    int16_t distTenths = -1;
    if (ok) {
        const long tenths = std::lround(static_cast<double>(snapshot.distanceCm) * 10.0);
        distTenths = static_cast<int16_t>(tenths);
    }

    const uint16_t distRaw = static_cast<uint16_t>(distTenths);
    outBuf[0] = Config::Ble::PROTOCOL_VERSION;
    outBuf[1] = flags;
    outBuf[2] = static_cast<uint8_t>(snapshot.zone);
    outBuf[3] = snapshot.consecutiveErrors;

    outBuf[4] = static_cast<uint8_t>(distRaw & 0xFFU);
    outBuf[5] = static_cast<uint8_t>((distRaw >> 8U) & 0xFFU);

    outBuf[6] = static_cast<uint8_t>(sequence & 0xFFU);
    outBuf[7] = static_cast<uint8_t>((sequence >> 8U) & 0xFFU);
    outBuf[8] = static_cast<uint8_t>((sequence >> 16U) & 0xFFU);
    outBuf[9] = static_cast<uint8_t>((sequence >> 24U) & 0xFFU);

    const uint32_t ms = snapshot.uptimeMs;
    outBuf[10] = static_cast<uint8_t>(ms & 0xFFU);
    outBuf[11] = static_cast<uint8_t>((ms >> 8U) & 0xFFU);
    outBuf[12] = static_cast<uint8_t>((ms >> 16U) & 0xFFU);
    outBuf[13] = static_cast<uint8_t>((ms >> 24U) & 0xFFU);

    return Config::Ble::BINARY_PAYLOAD_BYTES;
}

size_t TelemetryFormatter::formatDeviceInfoJson(char* outBuf, size_t outBufSize) {
    if (outBuf == nullptr || outBufSize == 0) {
        return 0;
    }
    const int written = std::snprintf(
        outBuf,
        outBufSize,
        "{\"v\":%u,\"fw\":\"%s\",\"hw\":\"%s\",\"sensor\":\"%s\"}",
        static_cast<unsigned>(Config::Ble::PROTOCOL_VERSION),
        Config::Ble::FIRMWARE_VERSION,
        Config::Ble::HARDWARE_TARGET,
        Config::Ble::SENSOR_MODEL
    );
    if (written < 0 || static_cast<size_t>(written) >= outBufSize) {
        return 0;
    }
    return static_cast<size_t>(written);
}

size_t TelemetryFormatter::formatThresholdConfigJson(char* outBuf, size_t outBufSize) {
    if (outBuf == nullptr || outBufSize == 0) {
        return 0;
    }
    const long safeT = std::lround(static_cast<double>(Config::Thresholds::SAFE_DISTANCE_CM) * 10.0);
    const long warnT = std::lround(static_cast<double>(Config::Thresholds::WARNING_DISTANCE_CM) * 10.0);
    const long dangerT = std::lround(static_cast<double>(Config::Thresholds::DANGER_DISTANCE_CM) * 10.0);

    const int written = std::snprintf(
        outBuf,
        outBufSize,
        "{\"v\":%u,\"safe\":%ld.%ld,\"warn\":%ld.%ld,\"danger\":%ld.%ld}",
        static_cast<unsigned>(Config::Ble::PROTOCOL_VERSION),
        safeT / 10, std::labs(safeT % 10),
        warnT / 10, std::labs(warnT % 10),
        dangerT / 10, std::labs(dangerT % 10)
    );
    if (written < 0 || static_cast<size_t>(written) >= outBufSize) {
        return 0;
    }
    return static_cast<size_t>(written);
}

}  // namespace ParkSense
