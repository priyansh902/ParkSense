# ParkSense — Smart Parking Assistance System (v1.0)

**ParkSense** is a portfolio-ready IoT smart parking assistance system built with an **ESP32**, an **HC-SR04** ultrasonic distance sensor, local **PWM LED + active buzzer** alerts, **Bluetooth Low Energy (NimBLE GATT)** telemetry, and a cross-platform **Flutter** application targeting **Android** and **Chrome Web**.

---

## Project Overview

- **Problem Solved:** Drivers parking in tight spaces need immediate, reliable proximity feedback both at the vehicle/sensor unit and on a mobile screen without relying on cloud connectivity.
- **Core Functionality:**
  - Measures obstacle distance in real time using an HC-SR04 ultrasonic sensor on an ESP32.
  - Filters noise with a 3-sample valid-only median window and enforces a 5-error fault / 3-sample consecutive recovery state machine (`SENSOR_ERROR`).
  - Evaluates 4 parking zones (`SAFE`, `CAUTION`, `WARNING`, `DANGER`) with `2.0 cm` boundary hysteresis.
  - Drives local visual (PWM LED) and audible (BC547 active buzzer) alerts independently of phone connectivity.
  - Streams live telemetry over BLE GATT (`JSON` when MTU permits, `14-byte` little-endian binary fallback at default 23-byte ATT MTU) to the ParkSense Flutter app.

---

## System Architecture

```mermaid
flowchart LR
    HCSR04["HC-SR04 Ultrasonic Sensor"] --> ESP32["ESP32 (UltrasonicSensor + SensorProcessor)"]
    ESP32 --> ZoneEval["ParkingZoneEvaluator (Hysteresis)"]
    ZoneEval --> Alerts["AlertController (LED PWM + BC547 Buzzer)"]
    ESP32 --> BLE["NimBLE GATT Server (BleTelemetryService)"]
    BLE -->|"BLE Notify (JSON / 14B Binary)"| FlutterBLE["Flutter BleConnectionService (universal_ble)"]
    FlutterBLE --> Decoder["TelemetryDecoder"]
    Decoder --> Controller["ParkSenseController (ChangeNotifier)"]
    Controller --> Dashboard["Responsive Dashboard / Devices / Settings"]
```

---

## Hardware Documentation

### Components & Confirmed GPIO Mapping
| Component / Signal | ESP32 Pin | Mode / Configuration |
| --- | --- | --- |
| HC-SR04 `TRIG` | `GPIO 18` | `OUTPUT` (10 µs trigger pulse) |
| HC-SR04 `ECHO` | `GPIO 34` | `INPUT` (input-only, 3.3 V logic) |
| LED Anode (PWM) | `GPIO 23` | `OUTPUT` (LEDC 5 kHz, 8-bit: `0–255`) |
| Buzzer Driver (BC547 Base) | `GPIO 19` | `OUTPUT` (`HIGH` / `LOW` NPN switch) |

### Electrical & Power Precautions
- **ECHO Voltage Divider:** Standard HC-SR04 modules operate at `5 V` (`VIN`) and output `5 V` on `ECHO`. Because `GPIO 34` is `3.3 V` logic (not 5 V-tolerant), use a resistive voltage divider or level shifter between `ECHO` and `GPIO 34`.
- **LED Current-Limiting Resistor:** Always wire a series current-limiting resistor on `GPIO 23`.
- **BC547 Buzzer Stage:** Drive the active buzzer through a BC547 NPN transistor with a base resistor on `GPIO 19` and a shared common `GND`.
- See [docs/hardware/README.md](docs/hardware/README.md) for full details and physical verification notes.

---

## Firmware Documentation

Built with **PlatformIO** (`espressif32 @ 9.0.0`, `esp32dev`, Arduino framework, `115200` baud) and **NimBLE-Arduino `2.6.1`**.

### Key Modules (`firmware/`)
- [config.h](firmware/include/config.h) — Central pins, thresholds, hysteresis, filter size, PWM, and BLE UUIDs.
- [UltrasonicSensor.cpp](firmware/src/UltrasonicSensor.cpp) — HC-SR04 trigger & `pulseIn()` capture (`30 ms` timeout).
- [SensorProcessor.cpp](firmware/src/SensorProcessor.cpp) — 3-sample valid-only median filter; enters `SENSOR_ERROR` after `5` consecutive invalid reads (clearing stale samples) and requires `3` consecutive valid reads to recover.
- [ParkingZoneEvaluator.cpp](firmware/src/ParkingZoneEvaluator.cpp) — Zone classification with `2.0 cm` hysteresis (`SAFE > 50`, `CAUTION 30–50`, `WARNING 15–30`, `DANGER <= 15` cm).
- [AlertController.cpp](firmware/src/AlertController.cpp) — Non-blocking `millis()` PWM LED & buzzer patterns.
- [TelemetryFormatter.cpp](firmware/src/TelemetryFormatter.cpp) & [BleTelemetryService.cpp](firmware/src/BleTelemetryService.cpp) — Versioned JSON/binary serialization and single-client NimBLE GATT server.

### Firmware Commands (from `firmware/`)
```bash
pio test -e native -v          # Run 37 host-based native Unity tests
pio run -e esp32dev            # Build ESP32 production firmware
pio run -e esp32dev -t upload  # Upload to connected ESP32
pio device monitor -b 115200   # Open Serial Monitor
```

---

## BLE Protocol Documentation

- **Advertising Name:** `ParkSense` (single active client; stops advertising on connect, restarts on disconnect).

| Entity | UUID | Properties |
| --- | --- | --- |
| **ParkSense Service** | `7a4b0001-6f3c-4d8e-9b2a-1e5f8c3d0000` | Primary |
| **Parking Telemetry** | `7a4b0002-6f3c-4d8e-9b2a-1e5f8c3d0000` | `READ`, `NOTIFY` |
| **Device Information** | `7a4b0003-6f3c-4d8e-9b2a-1e5f8c3d0000` | `READ` |
| **Threshold Config** | `7a4b0004-6f3c-4d8e-9b2a-1e5f8c3d0000` | `READ` (read-only) |

- **Zone Codes:** `0 = SAFE`, `1 = CAUTION`, `2 = WARNING`, `3 = DANGER`, `4 = SENSOR_ERROR`.
- **JSON Format (when `ATT MTU - 3 >= jsonLen`):**
  `{"v":1,"d":24.5,"z":2,"ok":1,"err":0,"seq":42,"ms":12340}` (`d` is `null` when `ok == 0`).
- **14-Byte Little-Endian Binary Fallback (default 23-byte ATT MTU):**
  - `[0]` `uint8` protocol version (`1`)
  - `[1]` `uint8` flags (bit `0` = valid, bit `1` = sensorError)
  - `[2]` `uint8` zone (`0..4`)
  - `[3]` `uint8` consecutive errors
  - `[4..5]` `int16` signed distance in `0.1 cm` (`-1` when invalid)
  - `[6..9]` `uint32` sequence number
  - `[10..13]` `uint32` ESP32 uptime (`ms`)

See [docs/architecture/README.md](docs/architecture/README.md) for the complete specification.

---

## Flutter Application Documentation

Located in [mobile/parksense_app/](mobile/parksense_app/), using **Flutter `3.44.6`**, **Dart `3.12.2`**, and **`universal_ble 3.5.1`** (BSD 3-Clause).

- **Android Permissions:** Configured in [AndroidManifest.xml](mobile/parksense_app/android/app/src/main/AndroidManifest.xml) for Android 12+ (`BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT`) and legacy Android `<= 30` (`BLUETOOTH`, `BLUETOOTH_ADMIN`, `ACCESS_FINE_LOCATION`).
- **Chrome Web Bluetooth:** Requires a secure context (`localhost` or `HTTPS`) and user selection of `ParkSense` in Chrome's native Bluetooth chooser.

### Flutter Commands (from `mobile/parksense_app/`)
```bash
flutter pub get
flutter analyze
flutter test
flutter build web
flutter build apk --debug
```

---

## Testing & Verification Status

| Area | Command / Method | Status |
| --- | --- | --- |
| **Native Firmware Logic** | `pio test -e native -v` | **Passed (`37/37` tests)** |
| **ESP32 Firmware Build** | `pio run -e esp32dev` | **Passed** (RAM `11.4%`, Flash `46.9%`) |
| **Flutter Static Analysis** | `flutter analyze` | **Passed (`0` issues)** |
| **Flutter Unit & Widget Tests** | `flutter test` | **Passed (`23/23` tests)** |
| **Flutter Web & Android Builds** | `flutter build web`, `flutter build apk --debug` | **Passed** |
| **Playwright UI QA (`localhost:7357`)** | `ui-redesign-qa.spec.ts` | **Passed** (`0` console/page errors) |
| **Live ESP32 BLE (Chrome Redesigned UI)** | Real ESP32 + Chrome Web BLE | **Verified** (`SAFE 140.0 cm`, `WARNING 25.0 cm`, `DANGER 9.1 cm`, `Binary (14B)`, `Device Details`, `Settings`) |
| **Live `CAUTION`, `SENSOR_ERROR`, Disconnect/Reconnect & Android Phone** | Physical ESP32 + Android phone | **Pending** separate capture / ADB phone test |

### Known Limitations
- Threshold Configuration is `READ`-only in v1.0 (authenticated pairing + NVS persistence deferred).
- `UltrasonicSensor` uses `pulseIn()` (`30 ms` worst-case timeout).
- Firebase, cloud sync, and session history are intentionally excluded from v1.0.

---

## Screenshots

- **Live Chrome Web BLE (`SAFE 140.0 cm`):** [01-safe-zone-live.png](docs/screenshots/final-verification/01-safe-zone-live.png)
- **Live Chrome Web BLE (`WARNING 25.0 cm`):** [02-warning-zone-live.png](docs/screenshots/final-verification/02-warning-zone-live.png)
- **Live Chrome Web BLE (`DANGER 9.1 cm`):** [03-danger-zone-live.png](docs/screenshots/final-verification/03-danger-zone-live.png)
- **Live Device Details & Settings:** [04-device-details-live.png](docs/screenshots/final-verification/04-device-details-live.png), [05-settings-connected-live.png](docs/screenshots/final-verification/05-settings-connected-live.png)
- **Mobile & Disconnected UI QA:** [02-dashboard-mobile.png](docs/screenshots/ui-redesign/02-dashboard-mobile.png), [08-disconnected.png](docs/screenshots/ui-redesign/08-disconnected.png)

---

## License

This project is licensed under the MIT License — see [LICENSE](LICENSE).
