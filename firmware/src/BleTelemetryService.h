#pragma once

#include <cstdint>
#include <NimBLEDevice.h>
#include "TelemetryFormatter.h"
#include "config.h"

namespace ParkSense {

/**
 * @brief Manages the ParkSense NimBLE GATT server, single-client lifecycle, and telemetry notifications.
 *
 * - Advertising name: ParkSense
 * - Single-client policy: stops advertising while connected, restarts immediately on disconnect.
 * - Adaptive MTU: sends UTF-8 JSON when negotiated MTU supports it; otherwise falls back to
 *   14-byte little-endian binary without truncation.
 * - Threshold Configuration characteristic is READ-only in this milestone.
 */
class BleTelemetryService {
public:
    BleTelemetryService();

    void begin();
    void publish(const TelemetrySnapshot& snapshot, bool notify);

    bool isClientConnected() const { return clientConnected_; }
    bool isTelemetrySubscribed() const { return telemetrySubscribed_; }
    uint16_t negotiatedMtu() const { return negotiatedMtu_; }

private:
    class ServerCallbacks : public NimBLEServerCallbacks {
    public:
        explicit ServerCallbacks(BleTelemetryService& parent) : parent_(parent) {}
        void onConnect(NimBLEServer* pServer, NimBLEConnInfo& connInfo) override;
        void onDisconnect(NimBLEServer* pServer, NimBLEConnInfo& connInfo, int reason) override;
        void onMTUChange(uint16_t MTU, NimBLEConnInfo& connInfo) override;

    private:
        BleTelemetryService& parent_;
    };

    class TelemetryCallbacks : public NimBLECharacteristicCallbacks {
    public:
        explicit TelemetryCallbacks(BleTelemetryService& parent) : parent_(parent) {}
        void onSubscribe(NimBLECharacteristic* pCharacteristic,
                         NimBLEConnInfo& connInfo,
                         uint16_t subValue) override;

    private:
        BleTelemetryService& parent_;
    };

    NimBLEServer* server_;
    NimBLECharacteristic* telemetryChar_;
    NimBLECharacteristic* deviceInfoChar_;
    NimBLECharacteristic* thresholdConfigChar_;

    ServerCallbacks serverCallbacks_;
    TelemetryCallbacks telemetryCallbacks_;
    TelemetryFormatter formatter_;

    volatile bool clientConnected_;
    volatile bool telemetrySubscribed_;
    volatile uint16_t negotiatedMtu_;
};

}  // namespace ParkSense
