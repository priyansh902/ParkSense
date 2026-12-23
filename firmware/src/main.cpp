#include <Arduino.h>

#include "AlertController.h"
#include "BleTelemetryService.h"
#include "ParkingZoneEvaluator.h"
#include "TelemetryFormatter.h"
#include "UltrasonicSensor.h"
#include "config.h"

namespace {
ParkSense::UltrasonicSensor sensor;
ParkSense::ParkingZoneEvaluator zoneEvaluator;
ParkSense::AlertController alertController;
ParkSense::BleTelemetryService bleService;

ParkSense::SensorMeasurement latestMeasurement{};
ParkSense::ParkingZone currentZone = ParkSense::ParkingZone::SAFE;

uint32_t lastSampleMs = 0;
uint32_t lastLogMs = 0;

void printStatus(const ParkSense::SensorMeasurement& measurement,
                 ParkSense::ParkingZone zone,
                 bool zoneChanged) {
    if (zoneChanged) {
        Serial.print("[ZONE CHANGE] ");
    }

    if (measurement.valid) {
        Serial.print("Distance: ");
        Serial.print(measurement.distanceCm, 2);
        Serial.print(" cm (raw: ");
        Serial.print(measurement.rawDistanceCm, 2);
        Serial.print(" cm) | Zone: ");
        Serial.println(ParkSense::ParkingZoneEvaluator::zoneToString(zone));
    } else {
        Serial.print("No echo / invalid reading (errors: ");
        Serial.print(measurement.consecutiveErrors);
        Serial.print(") | Zone: ");
        Serial.println(ParkSense::ParkingZoneEvaluator::zoneToString(zone));
    }
}
}  // namespace

void setup() {
    Serial.begin(ParkSense::Config::Logging::SERIAL_BAUD_RATE);

    sensor.begin();
    alertController.begin();
    bleService.begin();

    const uint32_t nowMs = millis();
    lastSampleMs = nowMs;
    lastLogMs = nowMs;

    Serial.println("========================================");
    Serial.println("ParkSense Smart Parking Assistance System");
    Serial.println("Modular Firmware + NimBLE GATT Initialized");
    Serial.println("========================================");
}

void loop() {
    const uint32_t nowMs = millis();
    bool zoneChanged = false;

    if (static_cast<uint32_t>(nowMs - lastSampleMs) >= ParkSense::Config::Sensor::SAMPLE_INTERVAL_MS) {
        lastSampleMs = nowMs;
        latestMeasurement = sensor.read();

        const ParkSense::ParkingZone previousZone = currentZone;
        currentZone = zoneEvaluator.evaluate(
            latestMeasurement.valid,
            latestMeasurement.distanceCm,
            latestMeasurement.sensorError
        );
        zoneChanged = (currentZone != previousZone);

        const ParkSense::TelemetrySnapshot snapshot{
            latestMeasurement.valid,
            latestMeasurement.distanceCm,
            currentZone,
            latestMeasurement.consecutiveErrors,
            nowMs
        };
        bleService.publish(snapshot, true);

        if (zoneChanged) {
            printStatus(latestMeasurement, currentZone, true);
            lastLogMs = nowMs;
        }
    }

    alertController.update(currentZone, latestMeasurement.distanceCm, nowMs);

    if (!zoneChanged &&
        static_cast<uint32_t>(nowMs - lastLogMs) >= ParkSense::Config::Logging::SERIAL_LOG_INTERVAL_MS) {
        lastLogMs = nowMs;
        printStatus(latestMeasurement, currentZone, false);
    }
}
