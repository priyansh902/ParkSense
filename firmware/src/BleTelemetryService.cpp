#include "BleTelemetryService.h"

namespace ParkSense {

BleTelemetryService::BleTelemetryService()
    : server_(nullptr),
      telemetryChar_(nullptr),
      deviceInfoChar_(nullptr),
      thresholdConfigChar_(nullptr),
      serverCallbacks_(*this),
      telemetryCallbacks_(*this),
      clientConnected_(false),
      telemetrySubscribed_(false),
      negotiatedMtu_(Config::Ble::DEFAULT_ATT_MTU) {}

void BleTelemetryService::ServerCallbacks::onConnect(NimBLEServer* pServer,
                                                     NimBLEConnInfo& connInfo) {
    (void)pServer;
    (void)connInfo;
    parent_.clientConnected_ = true;
    parent_.telemetrySubscribed_ = false;
    parent_.negotiatedMtu_ = Config::Ble::DEFAULT_ATT_MTU;

    // Single-client policy: stop advertising while a client is connected.
    NimBLEAdvertising* adv = NimBLEDevice::getAdvertising();
    if (adv != nullptr && adv->isAdvertising()) {
        adv->stop();
    }
}

void BleTelemetryService::ServerCallbacks::onDisconnect(NimBLEServer* pServer,
                                                        NimBLEConnInfo& connInfo,
                                                        int reason) {
    (void)pServer;
    (void)connInfo;
    (void)reason;
    parent_.clientConnected_ = false;
    parent_.telemetrySubscribed_ = false;
    parent_.negotiatedMtu_ = Config::Ble::DEFAULT_ATT_MTU;

    // Immediately restart advertising so the mobile client can reconnect.
    NimBLEDevice::startAdvertising();
}

void BleTelemetryService::ServerCallbacks::onMTUChange(uint16_t MTU, NimBLEConnInfo& connInfo) {
    (void)connInfo;
    parent_.negotiatedMtu_ = MTU;
}

void BleTelemetryService::TelemetryCallbacks::onSubscribe(NimBLECharacteristic* pCharacteristic,
                                                          NimBLEConnInfo& connInfo,
                                                          uint16_t subValue) {
    (void)pCharacteristic;
    (void)connInfo;
    // Bit 0 (0x0001) enables notifications; bit 1 (0x0002) enables indications.
    parent_.telemetrySubscribed_ = (subValue & 0x0001U) != 0;
}

void BleTelemetryService::begin() {
    NimBLEDevice::init(Config::Ble::DEVICE_NAME);
    NimBLEDevice::setMTU(Config::Ble::PREFERRED_MTU);

    server_ = NimBLEDevice::createServer();
    server_->setCallbacks(&serverCallbacks_);

    NimBLEService* service = server_->createService(Config::Ble::SERVICE_UUID);

    telemetryChar_ = service->createCharacteristic(
        Config::Ble::TELEMETRY_CHAR_UUID,
        NIMBLE_PROPERTY::READ | NIMBLE_PROPERTY::NOTIFY
    );
    telemetryChar_->setCallbacks(&telemetryCallbacks_);

    deviceInfoChar_ = service->createCharacteristic(
        Config::Ble::DEVICE_INFO_CHAR_UUID,
        NIMBLE_PROPERTY::READ
    );

    thresholdConfigChar_ = service->createCharacteristic(
        Config::Ble::THRESHOLD_CONFIG_CHAR_UUID,
        NIMBLE_PROPERTY::READ
    );

    char infoBuf[Config::Ble::MAX_JSON_PAYLOAD_BYTES]{};
    const size_t infoLen = TelemetryFormatter::formatDeviceInfoJson(infoBuf, sizeof(infoBuf));
    if (infoLen > 0) {
        deviceInfoChar_->setValue(reinterpret_cast<const uint8_t*>(infoBuf), infoLen);
    }

    char threshBuf[Config::Ble::MAX_JSON_PAYLOAD_BYTES]{};
    const size_t threshLen =
        TelemetryFormatter::formatThresholdConfigJson(threshBuf, sizeof(threshBuf));
    if (threshLen > 0) {
        thresholdConfigChar_->setValue(reinterpret_cast<const uint8_t*>(threshBuf), threshLen);
    }

    service->start();

    NimBLEAdvertising* advertising = NimBLEDevice::getAdvertising();
    advertising->addServiceUUID(Config::Ble::SERVICE_UUID);
    advertising->setName(Config::Ble::DEVICE_NAME);
    advertising->enableScanResponse(true);
    advertising->start();
}

void BleTelemetryService::publish(const TelemetrySnapshot& snapshot, bool notify) {
    if (telemetryChar_ == nullptr) {
        return;
    }

    const uint32_t seq = formatter_.nextSequence();

    char jsonBuf[Config::Ble::MAX_JSON_PAYLOAD_BYTES]{};
    const size_t jsonLen =
        TelemetryFormatter::formatJson(snapshot, seq, jsonBuf, sizeof(jsonBuf));

    // ATT notification/read payload limit is (MTU - 3). Use JSON when it fits; otherwise
    // use the 14-byte binary fallback so payloads are never silently truncated.
    const uint16_t mtu = negotiatedMtu_;
    const size_t attPayloadLimit = (mtu > 3) ? static_cast<size_t>(mtu - 3) : 20U;

    if (jsonLen > 0 && jsonLen <= attPayloadLimit) {
        telemetryChar_->setValue(reinterpret_cast<const uint8_t*>(jsonBuf), jsonLen);
    } else {
        uint8_t binBuf[Config::Ble::BINARY_PAYLOAD_BYTES]{};
        const size_t binLen =
            TelemetryFormatter::formatBinary(snapshot, seq, binBuf, sizeof(binBuf));
        if (binLen == 0) {
            return;
        }
        telemetryChar_->setValue(binBuf, binLen);
    }

    if (notify && clientConnected_ && telemetrySubscribed_) {
        telemetryChar_->notify();
    }
}

}  // namespace ParkSense
